import re
import os
import base64

INDEX_PATH = 'index (2) - Copy.html'
OUT_DIR = 'extracted_gallery_images'

def main():
    if not os.path.exists(INDEX_PATH):
        print(f"Cannot find {INDEX_PATH} in current folder. Run this script from the project root.")
        return
    with open(INDEX_PATH, 'r', encoding='utf-8') as f:
        text = f.read()

    # find const IMG1 = "data:image/..."
    pattern = re.compile(r"const\s+(IMG\d+)\s*=\s*\"(data:[^\"]+)\")
    matches = pattern.findall(text)
    if not matches:
        print('No embedded images found.')
        return

    os.makedirs(OUT_DIR, exist_ok=True)
    for name, data_url in matches:
        # data:[mime];base64,....
        try:
            header, b64 = data_url.split(',', 1)
        except ValueError:
            print(f'Invalid data URL for {name}, skipping')
            continue
        m = re.match(r'data:([\w/+-\.]+);base64', header)
        if not m:
            ext = 'jpg'
        else:
            mime = m.group(1)
            if mime == 'image/png': ext = 'png'
            elif mime == 'image/svg+xml': ext = 'svg'
            else: ext = 'jpg'
        out_name = f"{name}.{ext}"
        out_path = os.path.join(OUT_DIR, out_name)
        try:
            data = base64.b64decode(b64)
            with open(out_path, 'wb') as out:
                out.write(data)
            print(f'Wrote {out_path}')
        except Exception as e:
            print(f'Failed to write {out_path}:', e)

    print('\nDone. Upload the files in the "extracted_gallery_images" folder using the admin UI -> Gallery -> Upload New Photo.')

if __name__ == '__main__':
    main()
