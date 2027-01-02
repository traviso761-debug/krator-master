#!/usr/bin/env python3
"""Externalize base64 data-URL images in krator-world JSON containers into <case>/tex/*.webp sidecars.

Fields externalized:
  - textures[i]: {from: "png", png: "data:image/..."} -> {from: "file", file: "tex/img.<sha16>.webp"}
    Encoded as lossless WebP (exact=True) after alpha-edge RGB bleed (_fill_clear, matching KData._fill_clear in
    godot/krator/kdata.gd so cutout flora cards never mipmap to dark fringes, and normal/roughness maps stay bit-exact).
  - stage.ground.material.map: "data:image/..." -> "tex/ground.<sha16>.webp"
    Encoded as WebP quality=90 (RGB when alpha is uniformly 255).
  - stage.sky.png: "data:image/..." -> stage.sky.file = "tex/sky.<sha16>.webp"
    Encoded as lossless WebP (keeps smooth sky gradients free of 8-bit lossy banding).

All files land under <case>/tex/*.webp, which .gitattributes already tracks in Git LFS (`godot/data/**/tex/*.webp`)
and KratorCook.texture_file decodes, mipmaps, VRAM-compresses, and caches.

CLI usage:
  python3 tools/world_images.py --dry-run [godot/data]
  python3 tools/world_images.py [godot/data] [--jobs 8]
"""
import argparse, base64, concurrent.futures, glob, hashlib, io, json, os, sys
from PIL import Image, ImageStat


def _decode_data_url(url: str) -> bytes:
    comma = url.find(',')
    if comma < 0 or not url.startswith('data:image/'):
        raise ValueError('not a data:image/ URL')
    return base64.b64decode(url[comma + 1:])


def _prepare_image(raw: bytes) -> tuple[Image.Image, bool]:
    """Decode image bytes; drop uniform-255 alpha, or bleed solid mean RGB into alpha < 48 texels (KData._fill_clear)."""
    im = Image.open(io.BytesIO(raw))
    im.load()
    if im.mode in ('RGBA', 'LA', 'PA') or 'transparency' in im.info:
        rgba = im.convert('RGBA')
        alpha = rgba.getchannel('A')
        lo, _ = alpha.getextrema()
        if lo == 255:
            return rgba.convert('RGB'), False
        mask = alpha.point(lambda a: 255 if a >= 48 else 0)
        lo_m, hi_m = mask.getextrema()
        if hi_m > 0 and lo_m == 0:
            mean_rgb = tuple(int(v) for v in ImageStat.Stat(rgba, mask=mask).mean[:3])
            bg = Image.new('RGB', rgba.size, mean_rgb)
            bled = Image.composite(rgba.convert('RGB'), bg, mask)
            r, g, b = bled.split()
            return Image.merge('RGBA', (r, g, b, alpha)), True
        return rgba, True
    if im.mode != 'RGB':
        im = im.convert('RGB')
    return im, False


def _encode_webp(raw: bytes, lossy_quality: int | None = None) -> bytes:
    im, has_alpha = _prepare_image(raw)
    buf = io.BytesIO()
    if lossy_quality is None:
        save_kw = {'lossless': True, 'method': 4}
        if has_alpha:
            save_kw['exact'] = True
        im.save(buf, format='WEBP', **save_kw)
    else:
        im.save(buf, format='WEBP', quality=lossy_quality, method=4)
    return buf.getvalue()


def _write_sidecar(tex_dir: str, prefix: str, webp_bytes: bytes, dry_run: bool = False) -> str:
    h = hashlib.sha256(webp_bytes).hexdigest()[:16]
    fname = f'{prefix}.{h}.webp'
    if not dry_run:
        os.makedirs(tex_dir, exist_ok=True)
        dst = os.path.join(tex_dir, fname)
        if not (os.path.isfile(dst) and os.path.getsize(dst) == len(webp_bytes)):
            tmp = f'{dst}.tmp-{os.getpid()}'
            with open(tmp, 'wb') as f:
                f.write(webp_bytes)
            os.replace(tmp, dst)
    return f'tex/{fname}'


def extract_world_images(w: dict, out_dir: str, dry_run: bool = False) -> dict:
    """Rewrite inline data:image/ fields in `w` in-place to `tex/*.webp` sidecars under `out_dir`.

    Returns stats: {textures, ground, sky, b64_bytes, webp_bytes, files_written}.
    """
    tex_dir = os.path.join(out_dir, 'tex')
    cache: dict[tuple[str, int | None, str], tuple[str, int]] = {}
    stats = {'textures': 0, 'ground': 0, 'sky': 0, 'b64_bytes': 0, 'webp_bytes': 0, 'written': set()}

    def convert_one(url: str, prefix: str, quality: int | None) -> str:
        stats['b64_bytes'] += len(url)
        key = (prefix, quality, hashlib.sha256(url.encode('ascii', 'ignore')).hexdigest())
        if key in cache:
            rel, _ = cache[key]
            return rel
        raw = _decode_data_url(url)
        webp = _encode_webp(raw, lossy_quality=quality)
        rel = _write_sidecar(tex_dir, prefix, webp, dry_run=dry_run)
        cache[key] = (rel, len(webp))
        if rel not in stats['written']:
            stats['written'].add(rel)
            stats['webp_bytes'] += len(webp)
        return rel

    for t in w.get('textures') or []:
        if not isinstance(t, dict):
            continue
        url = t.get('png')
        if isinstance(url, str) and url.startswith('data:image/'):
            rel = convert_one(url, 'img', None)
            t['from'] = 'file'
            t['file'] = rel
            t.pop('png', None)
            stats['textures'] += 1

    stage = w.get('stage')
    if isinstance(stage, dict):
        ground = stage.get('ground')
        if isinstance(ground, dict) and isinstance(ground.get('material'), dict):
            gmat = ground['material']
            gmap = gmat.get('map')
            if isinstance(gmap, str) and gmap.startswith('data:image/'):
                gmat['map'] = convert_one(gmap, 'ground', 90)
                stats['ground'] += 1
        sky = stage.get('sky')
        if isinstance(sky, dict):
            spng = sky.get('png')
            if isinstance(spng, str) and spng.startswith('data:image/'):
                sky['file'] = convert_one(spng, 'sky', None)
                sky.pop('png', None)
                stats['sky'] += 1

    return {
        'textures': stats['textures'],
        'ground': stats['ground'],
        'sky': stats['sky'],
        'b64_bytes': stats['b64_bytes'],
        'webp_bytes': stats['webp_bytes'],
        'files_written': len(stats['written']),
    }


def migrate_world_file(wj_path: str, dry_run: bool = False) -> dict:
    old_size = os.path.getsize(wj_path)
    with open(wj_path, encoding='utf-8') as f:
        text = f.read()
    if 'data:image/' not in text:
        return {'path': wj_path, 'changed': False, 'old_json': old_size, 'new_json': old_size,
                'textures': 0, 'ground': 0, 'sky': 0, 'webp_bytes': 0, 'files_written': 0}
    w = json.loads(text)
    if not isinstance(w, dict) or w.get('format') != 'krator-world':
        return {'path': wj_path, 'changed': False, 'old_json': old_size, 'new_json': old_size,
                'textures': 0, 'ground': 0, 'sky': 0, 'webp_bytes': 0, 'files_written': 0}
    out_dir = os.path.dirname(wj_path)
    st = extract_world_images(w, out_dir, dry_run=dry_run)
    changed = (st['textures'] + st['ground'] + st['sky']) > 0
    if not changed:
        return {'path': wj_path, 'changed': False, 'old_json': old_size, 'new_json': old_size, **st}
    dumped = json.dumps(w, separators=(',', ':'))
    # Preserve trailing newline if original file had one
    if text.endswith('\n'):
        dumped += '\n'
    new_size = len(dumped.encode('utf-8'))
    if not dry_run:
        tmp = f'{wj_path}.tmp-{os.getpid()}'
        with open(tmp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(dumped)
        os.replace(tmp, wj_path)
        # Update sibling meta.json file sizes if present
        meta_p = os.path.join(out_dir, 'meta.json')
        if os.path.isfile(meta_p):
            try:
                with open(meta_p, encoding='utf-8') as mf:
                    mtxt = mf.read()
                meta = json.loads(mtxt)
                if isinstance(meta, dict) and isinstance(meta.get('files'), dict):
                    meta['files']['world.json'] = new_size
                    tdir = os.path.join(out_dir, 'tex')
                    if os.path.isdir(tdir):
                        meta['files']['tex/'] = sum(
                            os.path.getsize(os.path.join(tdir, fn))
                            for fn in os.listdir(tdir)
                            if os.path.isfile(os.path.join(tdir, fn))
                        )
                    indent = 2 if '\n  ' in mtxt else (1 if '\n ' in mtxt else None)
                    sep = (',', ': ') if indent else (',', ':')
                    mdumped = json.dumps(meta, indent=indent, separators=sep)
                    if mtxt.endswith('\n'):
                        mdumped += '\n'
                    mtmp = f'{meta_p}.tmp-{os.getpid()}'
                    with open(mtmp, 'w', encoding='utf-8', newline='\n') as mf:
                        mf.write(mdumped)
                    os.replace(mtmp, meta_p)
            except Exception:
                pass
    return {'path': wj_path, 'changed': True, 'old_json': old_size, 'new_json': new_size, **st}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description='Externalize inline data:image/ PNGs from world.json into tex/*.webp')
    ap.add_argument('roots', nargs='*', default=['godot/data'], help='folders or world.json files to scan')
    ap.add_argument('--dry-run', action='store_true', help='measure savings without writing files')
    ap.add_argument('--jobs', type=int, default=min(8, os.cpu_count() or 4), help='worker processes')
    args = ap.parse_args(argv)

    targets: list[str] = []
    for r in args.roots:
        if os.path.isfile(r):
            targets.append(r)
        elif os.path.isdir(r):
            targets.extend(sorted(glob.glob(os.path.join(r, '**', 'world.json'), recursive=True)))
    targets = sorted(set(targets))
    if not targets:
        print('world_images: no world.json files found')
        return 0

    tot_old = tot_new = tot_webp = tot_tex = tot_gnd = tot_sky = tot_changed = tot_files = 0
    with concurrent.futures.ProcessPoolExecutor(max_workers=max(1, args.jobs)) as ex:
        futs = [ex.submit(migrate_world_file, p, args.dry_run) for p in targets]
        for i, fut in enumerate(concurrent.futures.as_completed(futs), 1):
            r = fut.result()
            tot_old += r['old_json']
            tot_new += r['new_json']
            tot_webp += r['webp_bytes']
            tot_tex += r['textures']
            tot_gnd += r['ground']
            tot_sky += r['sky']
            tot_files += r['files_written']
            if r['changed']:
                tot_changed += 1
            if i % 50 == 0 or i == len(targets):
                print(f'  [{i}/{len(targets)}] migrated={tot_changed} json {tot_old/1e6:.1f} -> {tot_new/1e6:.1f} MB, '
                      f'new webp={tot_webp/1e6:.1f} MB ({tot_files} files)', flush=True)

    mode = 'DRY-RUN' if args.dry_run else 'MIGRATED'
    print(f'world_images ({mode}): {tot_changed}/{len(targets)} world.json updated | '
          f'textures={tot_tex}, ground={tot_gnd}, sky={tot_sky} | '
          f'JSON {tot_old/1e6:.1f} MB -> {tot_new/1e6:.1f} MB (saved {(tot_old - tot_new)/1e6:.1f} MB in plain git), '
          f'WebP sidecars={tot_webp/1e6:.1f} MB ({tot_files} files in tex/)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
