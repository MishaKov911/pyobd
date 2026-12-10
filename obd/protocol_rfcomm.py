import socket
import re

from serial import SerialException
from serial.urlhandler.protocol_socket import Serial as SocketSerial


class Serial(SocketSerial):

    def from_url(self, url):
        match = re.fullmatch(
            r"rfcomm://((?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}):(\d+)",
            url
        )

        if not match:
            raise SerialException("Invalid Bluetooth address")

        mac = match.group(1)
        channel = int(match.group(2))

        if not 1 <= channel <= 30:
            raise SerialException("Invalid RFCOMM channel")

        return mac, channel

    def open(self):
        self.logger = None

        if self.is_open:
            raise SerialException("Port already open")

        self._socket = None

        try:
            address = self.from_url(self.portstr)

            self._socket = socket.socket(
                socket.AF_BLUETOOTH,
                socket.SOCK_STREAM,
                socket.BTPROTO_RFCOMM
            )

            self._socket.settimeout(10)
            self._socket.connect(address)
            self._socket.setblocking(False)

            self.is_open = True
            self.reset_input_buffer()

        except Exception as error:
            if self._socket is not None:
                self._socket.close()

            self._socket = None
            self.is_open = False

            raise SerialException(
                f"Bluetooth connection failed: {error}"
            ) from error
