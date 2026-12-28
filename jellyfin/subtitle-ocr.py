"""Generate external text subtitles from embedded PGS in Jellyfin libraries."""

import argparse
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import tempfile
import time

LIBRARIES = (
    Path('/library/movies'),
    Path('/library/tvshows'),
    Path('/library/requests/movies'),
    Path('/library/requests/shows'),
)
VIDEO_EXTENSIONS = {'.mkv', '.mp4', '.m4v', '.ts', '.m2ts'}
TEXT_EXTENSIONS = {'.srt', '.vtt', '.ass', '.ssa', '.ttml'}
TEXT_CODECS = {'ass', 'ssa', 'subrip', 'webvtt', 'mov_text', 'text', 'ttml'}
LANGUAGES = {'en': {'en', 'eng'}, 'fr': {'fr', 'fra', 'fre'}}
CUE = re.compile(r'^\d\d:\d\d:\d\d,\d{3} --> \d\d:\d\d:\d\d,\d{3}', re.M)
MAX_CONVERSIONS = 3
# A 4K remux can exceed 60 GB, and ffmpeg has to read all of it from a USB disk.
EXTRACT_TIMEOUT = 1200
MAX_ATTEMPTS = 3
STATE_FILE = Path('/library/movies/.subtitle-ocr-attempts.json')

def run(*command, timeout=30):
    return subprocess.run(command, check=True, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, timeout=timeout, text=True).stdout

def subtitle_tracks(video):
    output = run('ffprobe', '-v', 'error', '-select_streams', 's', '-show_streams',
                 '-of', 'json', str(video))
    return json.loads(output)['streams']

def file_identity(video):
    info = video.stat()
    return info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns

def has_external_text(video, aliases, forced):
    prefix = video.stem.casefold() + '.'
    for candidate in video.parent.iterdir():
        name = candidate.name.casefold()
        if not name.startswith(prefix) or candidate.suffix.casefold() not in TEXT_EXTENSIONS:
            continue
        if not candidate.is_file() or candidate.stat().st_size == 0:
            continue
        tags = set(name[len(prefix):].split('.')[:-1])
        if (tags & aliases or not tags) and ('forced' in tags) == forced:
            return True
    return False

def load_attempts():
    try:
        attempts = json.loads(STATE_FILE.read_text(encoding='utf-8'))
    except (OSError, ValueError):
        return {}
    return attempts if isinstance(attempts, dict) else {}

def save_attempts(attempts):
    pending = STATE_FILE.with_suffix('.tmp')
    pending.write_text(json.dumps(attempts, indent=1), encoding='utf-8')
    pending.replace(STATE_FILE)

def attempt_key(video, language, forced):
    # Size and mtime are part of the key, so a replaced video gets fresh attempts.
    info = video.stat()
    return f'{video}|{info.st_size}|{info.st_mtime_ns}|{language}|{forced}'

def convert(video, track, language, forced):
    original = file_identity(video)
    flags = '.forced' if forced else ''
    output = video.with_name(f'{video.stem}.{language}{flags}.srt')
    with tempfile.TemporaryDirectory(prefix='pgs-', dir='/tmp') as tmp:
        track_file = Path(tmp, f'subtitle.{language}.sup')
        run('ffmpeg', '-v', 'error', '-nostdin', '-i', str(video),
            '-map', f'0:{track["index"]}', '-c:s', 'copy', '-f', 'sup', str(track_file), timeout=EXTRACT_TIMEOUT)
        run('pgsrip', '--engine', 'tesseract', '--no-tesseract-download',
            '-w', '2', str(track_file), timeout=720)
        text_files = list(Path(tmp).glob('*.srt'))
        if len(text_files) != 1 or not CUE.search(text_files[0].read_text(encoding='utf-8-sig')):
            raise ValueError('OCR did not generate a usable SRT')
        if not video.is_file() or file_identity(video) != original:
            print(f'Skipped changed import: {video.name}', flush=True)
            return
        if has_external_text(video, LANGUAGES[language], forced):
            return
        with tempfile.NamedTemporaryFile(dir=video.parent, prefix='.subtitle-', delete=False) as pending:
            stage = Path(pending.name)
            try:
                with text_files[0].open('rb') as text_track:
                    shutil.copyfileobj(text_track, pending)
                pending.close()
                stage.chmod(stat.S_IRUSR | stat.S_IWUSR | stat.S_IRGRP | stat.S_IROTH)
                try:
                    output.hardlink_to(stage)
                except FileExistsError:
                    return
            finally:
                stage.unlink(missing_ok=True)
        print(f'Created {output.name}', flush=True)

def plans(video):
    tracks = subtitle_tracks(video)
    for language, aliases in LANGUAGES.items():
        localized = [track for track in tracks if track.get('tags', {}).get('language', '').lower() in aliases]
        for forced in (False, True):
            matching = [track for track in localized if bool(track.get('disposition', {}).get('forced')) == forced]
            if any(track.get('codec_name') in TEXT_CODECS for track in matching):
                continue
            if has_external_text(video, aliases, forced):
                continue
            images = [track for track in matching if track.get('codec_name') == 'hdmv_pgs_subtitle']
            if images:
                yield max(images, key=lambda track: track.get('disposition', {}).get('default', 0)), language, forced

def scan(roots):
    attempted = 0
    failures = 0
    now = time.time()
    attempts = load_attempts()
    for root in roots:
        for video in sorted(root.rglob('*')):
            if video.suffix.casefold() not in VIDEO_EXTENSIONS or video.is_symlink() or not video.is_file():
                continue
            if now - video.stat().st_ctime < 45:
                continue
            try:
                for track, language, forced in plans(video):
                    key = attempt_key(video, language, forced)
                    if attempts.get(key, 0) >= MAX_ATTEMPTS:
                        print(f'Giving up on {video.name} ({language}) after {MAX_ATTEMPTS} attempts.', flush=True)
                        continue
                    attempted += 1
                    # Recorded before starting, so a killed job counts too.
                    attempts[key] = attempts.get(key, 0) + 1
                    save_attempts(attempts)
                    try:
                        convert(video, track, language, forced)
                        del attempts[key]
                        save_attempts(attempts)
                    except (OSError, ValueError, subprocess.SubprocessError) as error:
                        failures += 1
                        print(f'OCR failed for {video.name} ({language}): {type(error).__name__}', flush=True)
                    if attempted >= MAX_CONVERSIONS:
                        print('Reached this run’s conversion limit.', flush=True)
                        return failures
            except (OSError, ValueError, subprocess.SubprocessError) as error:
                failures += 1
                print(f'Could not inspect {video.name}: {type(error).__name__}', flush=True)
    print(f'Checked all libraries. OCR attempts: {attempted}, errors: {failures}.', flush=True)
    return failures

def prepare_ocr_models():
    source = Path(os.environ['TESSDATA_PREFIX'])
    destination = Path('/tmp/subtitle-ocr-tessdata')
    destination.mkdir(exist_ok=True)
    for model in ('eng.traineddata', 'fra.traineddata'):
        shutil.copyfile(source / model, destination / model)
    os.environ['TESSDATA_PREFIX'] = str(destination)

def main():
    prepare_ocr_models()
    parser = argparse.ArgumentParser()
    parser.add_argument('--test-video', type=Path)
    args = parser.parse_args()
    if args.test_video:
        video = args.test_video
        selected = list(plans(video))
        if not selected:
            raise RuntimeError('Test video did not have an image track needing OCR')
        convert(video, *selected[0])
        if not has_external_text(video, {'en','eng'}, False) or list(plans(video)):
            raise RuntimeError('Test conversion or duplicate prevention failed')
        print('Test passed: OCR generated a usable English SRT and skips it on repeat.', flush=True)
        return 0
    return 1 if scan(LIBRARIES) else 0

if __name__ == '__main__':
    raise SystemExit(main())
