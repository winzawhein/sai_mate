#!/usr/bin/env python3
"""Create the local Android release key once. Never overwrite an existing identity."""
from pathlib import Path
import os
import secrets
import shutil
import subprocess

root = Path(__file__).resolve().parents[1]
keystore = root / 'android/keystores/sai-mate-release.jks'
properties = root / 'android/key.properties'
if keystore.exists() or properties.exists():
    raise SystemExit('Signing files already exist. Back them up; do not regenerate your release identity.')
keytool = shutil.which('keytool')
studio_keytool = Path('/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool')
if studio_keytool.exists():
    keytool = str(studio_keytool)
if not keytool:
    raise SystemExit('Install a JDK and put keytool on PATH.')
os.umask(0o077)
keystore.parent.mkdir(parents=True, exist_ok=True)
password = secrets.token_urlsafe(36)
env = dict(os.environ, SAI_MATE_SIGNING_PASSWORD=password)
subprocess.run([
    keytool, '-genkeypair', '-noprompt', '-keystore', str(keystore),
    '-storetype', 'JKS', '-keyalg', 'RSA', '-keysize', '3072', '-validity', '10000',
    '-alias', 'sai-mate-release', '-dname', 'CN=Sai Mate, O=Jacy, C=MM',
    '-storepass:env', 'SAI_MATE_SIGNING_PASSWORD', '-keypass:env', 'SAI_MATE_SIGNING_PASSWORD',
], env=env, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
with properties.open('x') as output:
    output.write(f'storePassword={password}\nkeyPassword={password}\nkeyAlias=sai-mate-release\nstoreFile=keystores/sai-mate-release.jks\n')
keystore.chmod(0o600)
properties.chmod(0o600)
print('Created private android/keystores/sai-mate-release.jks and android/key.properties. Back up both files securely.')
