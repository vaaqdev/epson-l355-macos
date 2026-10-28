#!/usr/bin/env python3
"""Run a real SANE backend with an isolated epson2 network configuration.

Experimental on L355 Wi-Fi. No discovery, global configuration edits or shell.
Python 3.9+; install Python separately on macOS if unavailable.
"""
import argparse
import ipaddress
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def ipv4(value):
    try:
        address = ipaddress.IPv4Address(value)
    except ipaddress.AddressValueError as exc:
        raise argparse.ArgumentTypeError("Indica una IPv4 válida") from exc
    if address.is_unspecified or address.is_multicast or address.is_loopback or int(address) == 0xffffffff:
        raise argparse.ArgumentTypeError("Usa la IPv4 unicast de tu impresora")
    return str(address)


def command(binary, address, output, dpi):
    device = "epson2:net:" + address
    args = [str(binary), "--device-name", device]
    if output is None:
        return args + ["--help"]
    return args + ["--format=pnm", "--mode", "Color", "--resolution", str(dpi)]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ip", type=ipv4)
    parser.add_argument("--scanimage", type=Path,
                        default=Path("/Library/EpsonL355Open/sane/bin/scanimage"))
    parser.add_argument("--output", type=Path, help="Nuevo archivo .pnm; omitir para consultar opciones")
    parser.add_argument("--dpi", type=int, choices=[75, 150, 300, 600], default=150)
    parser.add_argument("--timeout", type=int, choices=range(1, 601), default=120,
                        metavar="1..600")
    opts = parser.parse_args(argv)
    binary = opts.scanimage.expanduser().resolve()
    if not binary.is_file():
        parser.error("No existe scanimage; primero compila/instala SANE")
    if opts.output and opts.output.suffix.lower() != ".pnm":
        parser.error("La salida debe terminar en .pnm")
    print("Experimental: epson2 por Wi-Fi no está validado con L355.", file=sys.stderr)
    # Keep only a private epson2 config; never load global DLL backends.
    with tempfile.TemporaryDirectory(prefix="l355-sane-") as config:
        Path(config, "dll.conf").write_text("epson2\n", encoding="ascii")
        Path(config, "epson2.conf").write_text("net " + opts.ip + "\n", encoding="ascii")
        env = dict(os.environ, SANE_CONFIG_DIR=config)
        args = command(binary, opts.ip, opts.output, opts.dpi)
        try:
            if opts.output is None:
                return subprocess.run(args, env=env, timeout=opts.timeout, check=False).returncode
            # Exclusive creation: no overwrite, even for existing symlinks.
            with opts.output.open("xb") as stream:
                try:
                    result = subprocess.run(args, env=env, stdout=stream,
                                            timeout=opts.timeout, check=False)
                except (OSError, subprocess.TimeoutExpired):
                    print("Escaneo interrumpido; salida parcial conservada.", file=sys.stderr)
                    raise
            if result.returncode:
                print("Falló el backend; salida posiblemente parcial.", file=sys.stderr)
                return result.returncode
            with opts.output.open("rb") as stream:
                magic = stream.read(2)
            if magic not in (b"P4", b"P5", b"P6"):
                print("El backend no devolvió una imagen PNM válida.", file=sys.stderr)
                return 1
            print("Imagen guardada. Esto no certifica calidad ni compatibilidad.", file=sys.stderr)
            return 0
        except (OSError, subprocess.TimeoutExpired) as exc:
            print("Error: " + str(exc), file=sys.stderr)
            return 1


if __name__ == "__main__":
    sys.exit(main())
