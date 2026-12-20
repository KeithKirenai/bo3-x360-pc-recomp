#!/usr/bin/env python3
"""Minimal XDVDFS (Xbox/Xbox360 disc & GOD/SVOD) reader: list + extract."""
import re, struct, sys, os

SECTOR = 2048
MAGIC = b"MICROSOFT*XBOX*MEDIA"
PAGE = 0x1000
SVOD_BLOCKS_PER_GROUP = 204
SVOD_GROUP_PAGES = 1 + SVOD_BLOCKS_PER_GROUP  # 1 L0 hash block + 204 data blocks
SVOD_GROUPS_PER_FILE = 203
SVOD_DATA_PAGES_PER_FILE = SVOD_GROUPS_PER_FILE * SVOD_BLOCKS_PER_GROUP  # 41412


def _svod_data_pages_in_file(file_size):
    """Number of 0x1000 data pages stored in a single DataXXXX file."""
    total_pages = file_size // PAGE
    if total_pages <= 2:
        return 0
    rem = total_pages - 1  # skip L1 hash block at page 0
    full_groups = min(rem // SVOD_GROUP_PAGES, SVOD_GROUPS_PER_FILE)
    pages = full_groups * SVOD_BLOCKS_PER_GROUP
    if full_groups < SVOD_GROUPS_PER_FILE:
        tail = rem % SVOD_GROUP_PAGES
        if tail > 1:
            pages += tail - 1  # skip L0 hash block at start of partial group
    return pages


def _find_svod_header_and_data(path):
    """Resolve an ISO/GOD/SVOD path to (header_path, data_dir), or None for a plain ISO."""
    path = os.path.abspath(path)
    if os.path.isdir(path):
        if os.path.basename(path).lower().endswith(".data"):
            header = path[:-5]
            if os.path.isfile(header):
                return header, path
        candidates = [path]
        sub = os.path.join(path, "00007000")
        if os.path.isdir(sub):
            candidates.insert(0, sub)
        for folder in candidates:
            for name in sorted(os.listdir(folder)):
                full = os.path.join(folder, name)
                data_dir = full + ".data"
                if os.path.isfile(full) and os.path.isdir(data_dir):
                    return full, data_dir
        raise RuntimeError(f"No Xbox 360 GOD/SVOD header and .data folder found in {path}")
    data_dir = path + ".data"
    if os.path.isdir(data_dir):
        return path, data_dir
    return None


class SvodFile:
    """File-like reader presenting Xbox 360 GOD/SVOD DataXXXX files as a flat image."""

    def __init__(self, header_path, data_dir):
        with open(header_path, "rb") as hf:
            head = hf.read(0x400)
        if len(head) < 0x3A0 or head[:4] not in (b"LIVE", b"PIRS", b"CON "):
            raise RuntimeError(f"Invalid GOD/SVOD header magic in {header_path}")
        content_type = struct.unpack_from(">I", head, 0x344)[0]
        if content_type != 0x00007000:
            raise RuntimeError(f"Unexpected content type 0x{content_type:08X} in {header_path} (expected 0x00007000)")
        # SvodVolumeDescriptor starts at 0x379 (size 0x24)
        self.flags = head[0x391]
        self.data_block_count = head[0x392] | (head[0x393] << 8) | (head[0x394] << 16)
        self.data_block_offset = head[0x395] | (head[0x396] << 8) | (head[0x397] << 16)
        self.enhanced_gdf = bool(self.flags & 0x40)

        data_files = []
        for name in os.listdir(data_dir):
            m = re.fullmatch(r"Data(\d+)", name, re.IGNORECASE)
            if m:
                data_files.append((int(m.group(1)), os.path.join(data_dir, name)))
        if not data_files:
            raise RuntimeError(f"No DataXXXX files found in {data_dir}")
        data_files.sort()
        self.paths = [p for _, p in data_files]
        self.sizes = [os.path.getsize(p) for p in self.paths]
        self.data_pages = [_svod_data_pages_in_file(s) for s in self.sizes]
        self.prefix_pages = []
        total = 0
        for count in self.data_pages:
            self.prefix_pages.append(total)
            total += count
        self.size = total * PAGE
        self.handles = [None] * len(self.paths)
        self.pos = 0

    def _handle(self, idx):
        h = self.handles[idx]
        if h is None:
            h = open(self.paths[idx], "rb")
            self.handles[idx] = h
        return h

    def seek(self, offset, whence=os.SEEK_SET):
        if whence == os.SEEK_SET:
            self.pos = offset
        elif whence == os.SEEK_CUR:
            self.pos += offset
        elif whence == os.SEEK_END:
            self.pos = self.size + offset
        else:
            raise ValueError(f"Invalid whence: {whence}")
        if self.pos < 0:
            raise ValueError("Negative seek position")
        return self.pos

    def tell(self):
        return self.pos

    def read(self, n=-1):
        if n is None or n < 0:
            n = self.size - self.pos
        if n <= 0 or self.pos >= self.size:
            return b""
        n = min(n, self.size - self.pos)
        chunks = []
        remaining = n
        voff = self.pos
        while remaining > 0:
            page = voff // PAGE
            page_off = voff % PAGE
            # Locate DataXXXX file index (all full files have SVOD_DATA_PAGES_PER_FILE pages)
            file_idx = page // SVOD_DATA_PAGES_PER_FILE
            if file_idx >= len(self.paths):
                break
            if page < self.prefix_pages[file_idx]:
                # Fallback if an intermediate file was unexpectedly short
                file_idx = 0
                while file_idx + 1 < len(self.paths) and page >= self.prefix_pages[file_idx + 1]:
                    file_idx += 1
            local_page = page - self.prefix_pages[file_idx]
            if local_page >= self.data_pages[file_idx]:
                break
            group = local_page // SVOD_BLOCKS_PER_GROUP
            in_group = local_page % SVOD_BLOCKS_PER_GROUP
            # Physical layout: 1 L1 hash page + group * (1 L0 + 204 data) + 1 L0 + in_group
            phys_page = 1 + group * SVOD_GROUP_PAGES + 1 + in_group
            phys_off = phys_page * PAGE + page_off
            # Can read contiguously until end of current 204-page group
            pages_left_in_group = SVOD_BLOCKS_PER_GROUP - in_group
            bytes_left_in_group = pages_left_in_group * PAGE - page_off
            take = min(remaining, bytes_left_in_group)
            h = self._handle(file_idx)
            h.seek(phys_off)
            chunk = h.read(take)
            if not chunk:
                break
            chunks.append(chunk)
            got = len(chunk)
            voff += got
            remaining -= got
            if got < take:
                break
        self.pos = voff
        return b"".join(chunks)

    def close(self):
        for i, h in enumerate(self.handles):
            if h is not None:
                h.close()
                self.handles[i] = None


class XDvdFs:
    def __init__(self, path):
        svod = _find_svod_header_and_data(path)
        self.is_svod = svod is not None
        self.sector_bias = 0
        if self.is_svod:
            header_path, data_dir = svod
            self.f = SvodFile(header_path, data_dir)
            self.image_size = self.f.size
        else:
            self.f = open(path, "rb")
            self.image_size = os.fstat(self.f.fileno()).st_size
        self.base = self._find_base()
        if self.base + 32 * SECTOR + SECTOR > self.image_size:
            raise RuntimeError("Volume descriptor sector beyond image bounds")
        self.f.seek(self.base + 32 * SECTOR)
        vd = self.f.read(SECTOR)
        assert vd[:20] == MAGIC and vd[0x7EC:0x800] == MAGIC, "bad volume descriptor"
        self.root_sector, self.root_size = struct.unpack_from("<II", vd, 0x14)
        if self.is_svod:
            self.sector_bias = self._resolve_svod_sector_bias()
        if self._sector_offset(self.root_sector) + self.root_size > self.image_size:
            raise RuntimeError("Root directory sector range exceeds image size")
        self.visited_dirs = set()

    def _sector_offset(self, sector):
        return self.base + (sector - self.sector_bias) * SECTOR

    def _find_base(self):
        candidates = [0x0, 0xFD90000, 0x2080000, 0x18300000, 0x18310000]
        if self.is_svod:
            candidates = [0x0, 0x1000, 0x2000, self.f.data_block_offset * PAGE] + candidates
        for off in candidates:
            if off >= 0 and off + 32 * SECTOR + 20 <= self.image_size:
                self.f.seek(off + 32 * SECTOR)
                if self.f.read(20) == MAGIC:
                    return off
        if self.is_svod:
            limit = min(self.image_size - (32 * SECTOR + 20), 4 * 1024 * 1024)
            for off in range(0, max(limit, 0), PAGE):
                self.f.seek(off + 32 * SECTOR)
                if self.f.read(20) == MAGIC:
                    return off
        raise RuntimeError("XDVDFS magic not found at known offsets")

    def _dir_looks_valid(self, bias):
        start = self.base + (self.root_sector - bias) * SECTOR
        if start < 0 or start + self.root_size > self.image_size or self.root_size < 14:
            return False
        self.f.seek(start)
        data = self.f.read(self.root_size)
        if len(data) < 14:
            return False
        left, right, fstart, fsize, attr, nlen = struct.unpack_from("<HHIIBB", data, 0)
        if left == 0xFFFF or nlen == 0 or 14 + nlen > len(data):
            return False
        name = data[14:14 + nlen]
        return all(32 <= b < 127 for b in name)

    def _resolve_svod_sector_bias(self):
        # Standard SVOD: sectors are relative to self.base.
        # Enhanced GDF (flags & 0x40): root/entry sectors are biased by
        # data_block_offset * 2 (since a data block is 0x1000 = 2 sectors).
        # Prefer the convention that actually decodes a valid root directory.
        block_bias = self.f.data_block_offset * 2
        order = [block_bias, 0] if self.f.enhanced_gdf else [0, block_bias]
        # Also account for the 0x1000/0x2000 padding cases seen in some GOD tools.
        for extra in (self.base // SECTOR,):
            if extra not in order:
                order.append(extra)
        seen = set()
        for bias in order:
            if bias in seen or bias < 0:
                continue
            seen.add(bias)
            if self._dir_looks_valid(bias):
                return bias
        return 0

    def _read(self, sector, size):
        start = self._sector_offset(sector)
        if start < 0 or start + size > self.image_size:
            raise ValueError(f"Requested sector range [{start}, {start + size}) exceeds image size {self.image_size}")
        self.f.seek(start)
        return self.f.read(size)

    def _walk_dir(self, sector, size, prefix="", depth=0):
        if size == 0 or depth > 32:
            return
        if sector in self.visited_dirs:
            return
        self.visited_dirs.add(sector)

        data = self._read(sector, size)
        stack = [0]
        seen = set()
        while stack:
            off = stack.pop()
            if off in seen or off * 4 + 14 > len(data):
                continue
            seen.add(off)
            p = off * 4
            left, right, start, fsize, attr, nlen = struct.unpack_from("<HHIIBB", data, p)
            if left == 0xFFFF:
                continue
            if p + 14 + nlen > len(data):
                continue
            raw_name = data[p + 14 : p + 14 + nlen].decode("latin-1", errors="replace")
            # Sanitize name to avoid directory traversal
            name = raw_name.replace("/", "_").replace("\\", "_")
            if name in (".", "..") or not name:
                continue
            if left:
                stack.append(left)
            if right:
                stack.append(right)
            full = prefix + name
            if attr & 0x10:  # directory
                yield (full + "/", start, fsize, attr, True)
                yield from self._walk_dir(start, fsize, full + "/", depth + 1)
            else:
                yield (full, start, fsize, attr, False)

    def walk(self):
        self.visited_dirs.clear()
        yield from self._walk_dir(self.root_sector, self.root_size)

    def extract(self, sector, size, dest):
        os.makedirs(os.path.dirname(dest) or ".", exist_ok=True)
        start = self._sector_offset(sector)
        if start < 0 or start + size > self.image_size:
            raise ValueError(f"File extraction range [{start}, {start + size}) exceeds image size {self.image_size}")
        self.f.seek(start)
        with open(dest, "wb") as o:
            left = size
            while left:
                chunk = self.f.read(min(1 << 22, left))
                if not chunk:
                    raise IOError(f"Truncated ISO read: expected {size} bytes, got {size - left}")
                o.write(chunk)
                left -= len(chunk)

if __name__ == "__main__":
    iso = sys.argv[1]
    fs = XDvdFs(iso)
    print(f"# {'SVOD/GOD' if fs.is_svod else 'ISO'} partition base = 0x{fs.base:X}, sector bias = {fs.sector_bias}, root sector {fs.root_sector}, size {fs.root_size}", file=sys.stderr)
    entries = sorted(fs.walk())
    if len(sys.argv) == 2:
        total = 0
        for name, sec, size, attr, isdir in entries:
            print(f"{'D' if isdir else 'F'} {size:12d} {sec:9d}  {name}")
            if not isdir:
                total += size
        print(f"# {len(entries)} entries, {total/1e9:.2f} GB of files", file=sys.stderr)
    else:
        outdir = sys.argv[2]
        outdir_canon = os.path.realpath(outdir)
        want = [w.lower() for w in sys.argv[3:]]
        for name, sec, size, attr, isdir in entries:
            if isdir or name.startswith("$SystemUpdate"):
                continue
            if want and not any(w in name.lower() for w in want):
                continue
            dest = os.path.realpath(os.path.join(outdir, name))
            if not dest.startswith(outdir_canon + os.sep) and dest != outdir_canon:
                print(f"Skipping unsafe path: {name}", file=sys.stderr)
                continue
            if os.path.exists(dest) and os.path.getsize(dest) == size:
                print(f"already exists: {name}")
                continue
            fs.extract(sec, size, dest)
            print(f"extracted {name} -> {dest} ({size} bytes)")
