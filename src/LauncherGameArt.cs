using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

namespace KKND.Mods
{
    internal static class LauncherGameArt
    {
        const int MaximumBytes = 16 * 1024 * 1024;

        // Read known menu assets only when the game EXE exists beside the launcher; never execute or modify it.
        internal static bool TryLoad(string root, out Bitmap brand, out Bitmap battle)
        {
            brand = null; battle = null;
            if (!File.Exists(Path.Combine(root, "kknd.exe"))) return false;
            foreach (string relative in new[] { "levels/menu_en.lvl", "levels/640/super.lvl", "levels/menu_fr.lvl", "levels/menu_de.lvl" })
            {
                string path = Path.Combine(root, relative);
                if (!File.Exists(path)) continue;
                Bitmap first = null, second = null;
                try
                {
                    byte[] data = ReadData(path);
                    int slots = MapSlots(data);
                    first = Decode(data, I(data, slots));
                    second = Decode(data, I(data, slots + 13 * 4));
                    brand = first; battle = second;
                    return true;
                }
                catch (InvalidDataException) { }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
                catch (ArgumentException) { }
                catch (ExternalException) { }
                catch (OverflowException) { }
                finally
                {
                    if (brand == null)
                    {
                        if (first != null) first.Dispose();
                        if (second != null) second.Dispose();
                    }
                }
            }
            return false;
        }

        static void Range(byte[] data, int offset, int length)
        {
            if (offset < 0 || length < 0 || offset > data.Length - length)
                throw new InvalidDataException("Menu artwork reference is outside the DATA block.");
        }

        static int I(byte[] data, int offset)
        { Range(data, offset, 4); return BitConverter.ToInt32(data, offset); }

        static bool Tag(byte[] data, int offset, string tag)
        { Range(data, offset, 4); return Encoding.ASCII.GetString(data, offset, 4) == tag; }

        static byte[] ReadData(string path)
        {
            using (var stream = File.OpenRead(path))
            using (var reader = new BinaryReader(stream))
            {
                if (stream.Length < 12 || stream.Length > MaximumBytes) throw new InvalidDataException("Invalid menu artwork size.");
                byte[] header = reader.ReadBytes(8);
                int length = (header[4] << 24) | (header[5] << 16) | (header[6] << 8) | header[7];
                if (!Tag(header, 0, "DATA") || length < 4 || length > MaximumBytes || length > stream.Length - 8)
                    throw new InvalidDataException("Invalid menu DATA header.");
                byte[] data = reader.ReadBytes(length);
                if (data.Length != length) throw new InvalidDataException("Truncated menu artwork.");
                return data;
            }
        }

        // LVL references are relative to the DATA body; do not relocate them or treat them as absolute addresses.
        static int MapSlots(byte[] data)
        {
            int toc = I(data, 0);
            Range(data, toc, 8);
            for (int n = 0, entry = toc; n < 128; n++, entry += 8)
            {
                int start = I(data, entry + 4);
                if (start == 0) break;
                if (!Tag(data, entry, "MAPD")) continue;
                int next = I(data, entry + 12), end = next == 0 ? toc : next;
                if (start < 4 || end < start || end > toc || (end - start) % 4 != 0 || (end - start) / 4 < 14)
                    throw new InvalidDataException("Invalid menu MAPD slots.");
                Range(data, start, end - start);
                return start;
            }
            throw new InvalidDataException("Menu MAPD artwork was not found.");
        }

        static Bitmap Decode(byte[] data, int map)
        {
            if (map < 4) throw new InvalidDataException("Missing menu image.");
            int layers = I(data, map);
            if (layers < 1 || layers > 16) throw new InvalidDataException("Invalid menu layer count.");
            int palette = checked(map + 8 + layers * 4);
            if (I(data, palette - 4) != 256) throw new InvalidDataException("Invalid menu palette.");
            Range(data, palette, 1024);
            int layer = I(data, map + 4);
            if (!Tag(data, layer, "LRCS") || I(data, layer + 4) != 32 || I(data, layer + 8) != 32)
                throw new InvalidDataException("Unsupported menu layer.");
            int columns = I(data, layer + 12), rows = I(data, layer + 16);
            if (columns < 1 || rows < 1 || columns > 64 || rows > 128 || (long)columns * rows * 1024 > 4194304)
                throw new InvalidDataException("Invalid menu image dimensions.");
            int width = columns * 32, height = rows * 32;
            Range(data, layer + 20, columns * rows * 4);
            var pixels = new byte[width * height];
            for (int y = 0; y < rows; y++) for (int x = 0; x < columns; x++)
            {
                int tile = I(data, layer + 20 + (y * columns + x) * 4);
                if (tile == 0) continue;
                Range(data, tile, 1028);
                int flags = I(data, tile);
                if (flags != 0 && flags != 1) throw new InvalidDataException("Unsupported menu tile.");
                for (int line = 0; line < 32; line++)
                    Buffer.BlockCopy(data, tile + 4 + line * 32, pixels, (y * 32 + line) * width + x * 32, 32);
            }

            // Preserve the original RGB palette and opaque tiles; assemble images only in memory.
            var result = new Bitmap(width, height, PixelFormat.Format8bppIndexed);
            try
            {
                ColorPalette colors = result.Palette;
                for (int i = 0; i < 256; i++) colors.Entries[i] = Color.FromArgb(data[palette+i*4], data[palette+i*4+1], data[palette+i*4+2]);
                result.Palette = colors;
                BitmapData locked = result.LockBits(new Rectangle(0,0,width,height), ImageLockMode.WriteOnly, PixelFormat.Format8bppIndexed);
                try { for (int y = 0; y < height; y++) Marshal.Copy(pixels, y * width, IntPtr.Add(locked.Scan0, y * locked.Stride), width); }
                finally { result.UnlockBits(locked); }
                return result;
            }
            catch { result.Dispose(); throw; }
        }
    }
}
