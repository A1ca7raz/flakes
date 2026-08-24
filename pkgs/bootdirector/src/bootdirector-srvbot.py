#!/usr/bin/env python3

"""Telegram frontend for the BootDirector API and Wake-on-LAN."""

from __future__ import annotations

import asyncio
import ipaddress
import logging
import os
import re
import socket
import time
from dataclasses import dataclass
from urllib.parse import urlparse

import httpx
from telegram import BotCommand, Update
from telegram.constants import ChatType
from telegram.ext import Application, ApplicationBuilder, CommandHandler, ContextTypes


DEFAULT_API_URL = "http://192.168.1.1/cgi-bin/bootdirector"
DEFAULT_WOL_BROADCAST = "192.168.1.255"
DEFAULT_WOL_PORT = 9
HTTP_TIMEOUT_SECONDS = 5.0
WOL_PACKET_COUNT = 3
WOL_PACKET_INTERVAL_SECONDS = 0.1

LOGGER = logging.getLogger("bootdirector.telegram_bot")


class ConfigurationError(ValueError):
    """Raised when the process environment is invalid."""


class BootDirectorError(RuntimeError):
    """Raised when the BootDirector API cannot complete an operation."""


@dataclass(frozen=True)
class Config:
    telegram_bot_token: str
    bootdirector_api_key: str
    allowed_user_ids: frozenset[int]
    wol_mac: str
    bootdirector_api_url: str = DEFAULT_API_URL
    wol_broadcast: str = DEFAULT_WOL_BROADCAST
    wol_port: int = DEFAULT_WOL_PORT

    @classmethod
    def from_environment(cls) -> "Config":
        token = _required_environment("TELEGRAM_BOT_TOKEN")
        api_key = _required_environment("BOOTDIRECTOR_API_KEY")
        user_ids = _parse_user_ids(
            _required_environment("TELEGRAM_ALLOWED_USER_IDS")
        )
        wol_mac = normalize_mac(_required_environment("WOL_MAC"))

        api_url = os.environ.get("BOOTDIRECTOR_API_URL", DEFAULT_API_URL).strip()
        parsed_url = urlparse(api_url)
        if parsed_url.scheme not in ("http", "https") or not parsed_url.netloc:
            raise ConfigurationError("BOOTDIRECTOR_API_URL must be an HTTP(S) URL")

        broadcast = os.environ.get("BOOTDIRECTOR_WOL_BROADCAST", DEFAULT_WOL_BROADCAST).strip()
        try:
            broadcast_address = ipaddress.ip_address(broadcast)
        except ValueError as error:
            raise ConfigurationError(
                "BOOTDIRECTOR_WOL_BROADCAST must be an IPv4 address"
            ) from error
        if broadcast_address.version != 4:
            raise ConfigurationError(
                "BOOTDIRECTOR_WOL_BROADCAST must be an IPv4 address"
            )

        port_text = os.environ.get("WOL_PORT", str(DEFAULT_WOL_PORT)).strip()
        try:
            port = int(port_text)
        except ValueError as error:
            raise ConfigurationError("WOL_PORT must be an integer") from error
        if not 1 <= port <= 65535:
            raise ConfigurationError("WOL_PORT must be between 1 and 65535")

        return cls(
            telegram_bot_token=token,
            bootdirector_api_key=api_key,
            allowed_user_ids=user_ids,
            wol_mac=wol_mac,
            bootdirector_api_url=api_url,
            wol_broadcast=broadcast,
            wol_port=port,
        )


def _required_environment(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        raise ConfigurationError(f"{name} is required")
    return value


def _parse_user_ids(value: str) -> frozenset[int]:
    parts = value.split(",")
    if not parts or any(not part.strip().isdigit() for part in parts):
        raise ConfigurationError(
            "TELEGRAM_ALLOWED_USER_IDS must be comma-separated numeric IDs"
        )

    user_ids = frozenset(int(part.strip()) for part in parts)
    if any(user_id <= 0 for user_id in user_ids):
        raise ConfigurationError("Telegram user IDs must be positive")
    return user_ids


def normalize_mac(value: str) -> str:
    compact = re.sub(r"[:-]", "", value.strip())
    if not re.fullmatch(r"[0-9A-Fa-f]{12}", compact):
        raise ConfigurationError("WOL_MAC must contain six hexadecimal octets")
    return ":".join(compact[index : index + 2] for index in range(0, 12, 2)).lower()


def make_magic_packet(mac: str) -> bytes:
    mac_bytes = bytes.fromhex(mac.replace(":", ""))
    return b"\xff" * 6 + mac_bytes * 16


def send_magic_packets(config: Config) -> None:
    packet = make_magic_packet(config.wol_mac)
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as wol_socket:
        wol_socket.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
        for packet_index in range(WOL_PACKET_COUNT):
            wol_socket.sendto(packet, (config.wol_broadcast, config.wol_port))
            if packet_index + 1 < WOL_PACKET_COUNT:
                time.sleep(WOL_PACKET_INTERVAL_SECONDS)
    LOGGER.info(
        "Sent %d WOL magic packets: mac=%s destination=%s:%d",
        WOL_PACKET_COUNT,
        config.wol_mac,
        config.wol_broadcast,
        config.wol_port,
    )


class BootDirectorClient:
    def __init__(self, config: Config, http_client: httpx.AsyncClient) -> None:
        self._config = config
        self._http_client = http_client

    async def status(self) -> str:
        try:
            response = await self._http_client.get(self._config.bootdirector_api_url)
        except httpx.HTTPError as error:
            raise BootDirectorError("无法连接 BootDirector API") from error
        entry = self._read_entry(response)
        LOGGER.info("BootDirector status succeeded: entry=%r", entry)
        return entry

    async def set_entry(self, entry: str) -> str:
        return await self._post({"action": "set", "entry": entry})

    async def toggle(self) -> str:
        return await self._post({"action": "toggle"})

    async def _post(self, data: dict[str, str]) -> str:
        try:
            response = await self._http_client.post(
                self._config.bootdirector_api_url,
                headers={
                    "Authorization": f"Bearer {self._config.bootdirector_api_key}"
                },
                data=data,
            )
        except httpx.HTTPError as error:
            raise BootDirectorError("无法连接 BootDirector API") from error
        entry = self._read_entry(response)
        LOGGER.info(
            "BootDirector action succeeded: action=%s requested_entry=%r entry=%r",
            data["action"],
            data.get("entry"),
            entry,
        )
        return entry

    @staticmethod
    def _read_entry(response: httpx.Response) -> str:
        if response.status_code != 200:
            raise BootDirectorError(
                f"BootDirector API 返回 HTTP {response.status_code}"
            )
        return response.text.strip()


def _config(context: ContextTypes.DEFAULT_TYPE) -> Config:
    return context.application.bot_data["config"]


def _client(context: ContextTypes.DEFAULT_TYPE) -> BootDirectorClient:
    return context.application.bot_data["bootdirector_client"]


def _is_authorized(update: Update, config: Config) -> bool:
    chat = update.effective_chat
    user = update.effective_user
    return bool(
        chat
        and chat.type == ChatType.PRIVATE
        and user
        and user.id in config.allowed_user_ids
    )


async def _reply(update: Update, message: str) -> None:
    if update.effective_message:
        await update.effective_message.reply_text(message)


async def _authorized(update: Update, context: ContextTypes.DEFAULT_TYPE) -> bool:
    authorized = _is_authorized(update, _config(context))
    if not authorized:
        LOGGER.warning(
            "Ignored an unauthorized command from Telegram user %s",
            update.effective_user.id if update.effective_user else "unknown",
        )
    else:
        message_text = (
            update.effective_message.text if update.effective_message else ""
        )
        command = message_text.partition(" ")[0] or "unknown"
        LOGGER.info(
            "Accepted Telegram command: user_id=%s command=%s",
            update.effective_user.id,
            command,
        )
    return authorized


HELP_TEXT = """BootDirector 远程启动控制

/status - 查看当前启动项
/set <entry> - 设置启动项
/toggle - 切换到下一个启动项
/wake - 发送 WOL 唤醒包
/boot <entry> - 设置启动项并唤醒主机
/help - 显示帮助"""


async def help_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if await _authorized(update, context):
        await _reply(update, HELP_TEXT)


async def status_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if not await _authorized(update, context):
        return
    if context.args:
        await _reply(update, "用法：/status")
        return
    try:
        entry = await _client(context).status()
    except BootDirectorError as error:
        LOGGER.warning("Status request failed: %s", error)
        await _reply(update, f"查询失败：{error}")
        return
    await _reply(update, f"当前启动项：{entry}")


def _entry_argument(arguments: list[str]) -> str | None:
    if len(arguments) != 1:
        return None
    return arguments[0]


async def set_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if not await _authorized(update, context):
        return
    entry = _entry_argument(context.args)
    if entry is None:
        await _reply(update, "用法：/set <entry>")
        return
    try:
        selected_entry = await _client(context).set_entry(entry)
    except BootDirectorError as error:
        LOGGER.warning("Set request failed: %s", error)
        await _reply(update, f"设置失败：{error}")
        return
    await _reply(update, f"启动项已设置为：{selected_entry}")


async def toggle_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if not await _authorized(update, context):
        return
    if context.args:
        await _reply(update, "用法：/toggle")
        return
    try:
        selected_entry = await _client(context).toggle()
    except BootDirectorError as error:
        LOGGER.warning("Toggle request failed: %s", error)
        await _reply(update, f"切换失败：{error}")
        return
    await _reply(update, f"启动项已切换为：{selected_entry}")


async def wake_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if not await _authorized(update, context):
        return
    if context.args:
        await _reply(update, "用法：/wake")
        return
    try:
        await asyncio.to_thread(send_magic_packets, _config(context))
    except OSError as error:
        LOGGER.warning("WOL send failed: %s", error)
        await _reply(update, "WOL 唤醒包发送失败。")
        return
    await _reply(update, "已发送 WOL 唤醒包。")


async def boot_command(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    if not await _authorized(update, context):
        return
    entry = _entry_argument(context.args)
    if entry is None:
        await _reply(update, "用法：/boot <entry>")
        return

    try:
        selected_entry = await _client(context).set_entry(entry)
    except BootDirectorError as error:
        LOGGER.warning("Boot set request failed: %s", error)
        await _reply(update, f"设置启动项失败，未发送 WOL：{error}")
        return

    try:
        await asyncio.to_thread(send_magic_packets, _config(context))
    except OSError as error:
        LOGGER.warning("Boot WOL send failed: %s", error)
        await _reply(
            update,
            f"启动项已设置为：{selected_entry}，但 WOL 唤醒包发送失败。",
        )
        return

    await _reply(update, f"启动项已设置为：{selected_entry}，WOL 唤醒包已发送。")


async def post_init(application: Application) -> None:
    await application.bot.set_my_commands(
        [
            BotCommand("status", "查看当前启动项"),
            BotCommand("set", "设置启动项"),
            BotCommand("toggle", "切换启动项"),
            BotCommand("wake", "发送 WOL 唤醒包"),
            BotCommand("boot", "设置启动项并唤醒主机"),
            BotCommand("help", "显示帮助"),
        ]
    )
    LOGGER.info("Telegram command menu registered")


async def post_shutdown(application: Application) -> None:
    await application.bot_data["http_client"].aclose()
    LOGGER.info("BootDirector Telegram bot resources closed")


async def error_handler(update: object, context: ContextTypes.DEFAULT_TYPE) -> None:
    error = context.error
    LOGGER.error(
        "Unhandled Telegram update error",
        exc_info=(type(error), error, error.__traceback__),
    )
    if isinstance(update, Update) and _is_authorized(update, _config(context)):
        try:
            await _reply(update, "操作失败，请查看服务日志。")
        except Exception:
            LOGGER.exception("Failed to send the error response")


def build_application(config: Config) -> Application:
    http_client = httpx.AsyncClient(
        timeout=httpx.Timeout(HTTP_TIMEOUT_SECONDS),
        follow_redirects=False,
    )
    application = (
        ApplicationBuilder()
        .token(config.telegram_bot_token)
        .concurrent_updates(False)
        .post_init(post_init)
        .post_shutdown(post_shutdown)
        .build()
    )
    application.bot_data["config"] = config
    application.bot_data["http_client"] = http_client
    application.bot_data["bootdirector_client"] = BootDirectorClient(
        config, http_client
    )

    application.add_handler(CommandHandler(("start", "help"), help_command))
    application.add_handler(CommandHandler("status", status_command))
    application.add_handler(CommandHandler("set", set_command))
    application.add_handler(CommandHandler("toggle", toggle_command))
    application.add_handler(CommandHandler("wake", wake_command))
    application.add_handler(CommandHandler("boot", boot_command))
    application.add_error_handler(error_handler)
    return application


def main() -> int:
    logging.basicConfig(
        level=os.environ.get("LOG_LEVEL", "INFO").upper(),
        format="%(asctime)s %(levelname)s %(name)s: %(message)s",
    )
    logging.getLogger("httpx").setLevel(logging.WARNING)

    try:
        config = Config.from_environment()
    except ConfigurationError as error:
        LOGGER.error("Invalid configuration: %s", error)
        return 2

    LOGGER.info(
        "Starting BootDirector Telegram bot: api_url=%s allowed_users=%d "
        "wol_mac=%s wol_destination=%s:%d",
        config.bootdirector_api_url,
        len(config.allowed_user_ids),
        config.wol_mac,
        config.wol_broadcast,
        config.wol_port,
    )
    application = build_application(config)
    try:
        application.run_polling(
            allowed_updates=["message"],
            drop_pending_updates=True,
        )
    finally:
        LOGGER.info("BootDirector Telegram bot stopped")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
