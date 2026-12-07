#!/usr/bin/env python3
"""Pilot: authorized camera-to-ECORESCUE bridge, Python 3 + FFmpeg."""
import base64
import getpass
import json
import os
import shutil
import subprocess
import time
import urllib.parse
import urllib.request

def post(base, room, operation, token, data):
    req = urllib.request.Request(
        base + "/api/rooms/" + room + "/" + operation,
        data=json.dumps(data).encode(),
        headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=10) as response:
        return json.load(response)

def frames(stream):
    buf = b""
    while True:
        chunk = stream.read(4096)
        if not chunk:
            break
        buf += chunk
        while True:
            start = buf.find(b"\xff\xd8")
            if start < 0:
                buf = buf[-1:]
                break
            end = buf.find(b"\xff\xd9", start + 2)
            if end < 0:
                buf = buf[start:]
                break
            yield buf[start:end+2]
            buf = buf[end+2:]
        if len(buf) > 1000000:
            buf = b""

def main():
    if not shutil.which("ffmpeg"):
        raise SystemExit("Install FFmpeg first / Instale FFmpeg primero.")
    invite = getpass.getpass("Private participant invitation / Invitación privada: ").strip()
    u = urllib.parse.urlsplit(invite)
    if u.scheme != "https" and not (u.scheme == "http" and u.hostname in ("localhost", "127.0.0.1")):
        raise SystemExit("Trusted HTTPS required / HTTPS confiable requerido.")
    if u.username or u.password:
        raise SystemExit("Invalid invitation.")
    room = urllib.parse.parse_qs(u.query).get("incident", [""])[0]
    token = urllib.parse.parse_qs(u.fragment).get("access", [""])[0]
    import re
    if not re.fullmatch(r"ER-[a-f0-9]{32}", room) or not re.fullmatch(r"[a-f0-9]{64}", token):
        raise SystemExit("Invalid incident invitation.")
    base = urllib.parse.urlunsplit((u.scheme, u.netloc, "", "", ""))
    source = getpass.getpass("Authorized camera input URL (RTSP, HTTP/MJPEG, UDP) or local file: ").strip()
    if not source:
        raise SystemExit("No camera source.")
    if input("Confirm you are authorized to transmit this camera [yes/si]: ").strip().lower() not in ("yes", "si", "sí"):
        return
    claim = post(base, room, "claim", token, {})
    session = claim["token"]
    cmd = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-nostdin"]
    if source.startswith("rtsp://"):
        cmd += ["-rtsp_transport", "tcp"]
    if os.path.isfile(source):
        cmd += ["-re"]
    cmd += ["-i", source, "-an", "-vf", "fps=1/3,scale=640:-2", "-c:v", "mjpeg", "-q:v", "12", "-f", "image2pipe", "pipe:1"]
    process = None
    try:
        process = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        last = 0.0
        for jpeg in frames(process.stdout):
            if len(jpeg) > 73500 or time.monotonic() - last < 2:
                continue
            image = "data:image/jpeg;base64," + base64.b64encode(jpeg).decode("ascii")
            try:
                post(base, room, "camera-frame", session, {"image": image})
                last = time.monotonic()
                print("Frame sent / Imagen transmitida", flush=True)
            except Exception:
                print("Frame not sent / Imagen no transmitida; check connection.", flush=True)
                time.sleep(3)
    except KeyboardInterrupt:
        pass
    finally:
        if process:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()
        try:
            post(base, room, "camera-stop", session, {})
        except Exception:
            pass

if __name__ == "__main__":
    main()
