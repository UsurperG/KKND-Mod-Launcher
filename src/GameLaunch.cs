using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;

namespace KKND.Mods
{
    public sealed class RunningGame : IDisposable
    {
        public Process Process { get; private set; }
        public uint RuntimeAddress { get; private set; }
        FileStream lease;
        internal RunningGame(Process process, FileStream session, uint address)
        { Process = process; lease = session; RuntimeAddress = address; }
        public void Dispose()
        { if (lease != null) { lease.Dispose(); lease = null; } Process.Dispose(); }
    }

    public static class GameLaunch
    {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct StartupInfo
        {
            public int cb;
            public string reserved, desktop, title;
            public int x, y, width, height, charsX, charsY, fill, flags;
            public short show, reservedBytes;
            public IntPtr reservedPointer, input, output, error;
        }
        [StructLayout(LayoutKind.Sequential)]
        struct ProcessInformation { public IntPtr process, thread; public int processId, threadId; }
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        static extern bool CreateProcessW(string application, StringBuilder command, IntPtr processAttributes,
            IntPtr threadAttributes, bool inherit, uint flags, IntPtr environment, string directory,
            ref StartupInfo startup, out ProcessInformation info);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern IntPtr VirtualAllocEx(IntPtr process, IntPtr address, UIntPtr bytes, uint type, uint protection);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool ReadProcessMemory(IntPtr process, IntPtr address, byte[] data, UIntPtr bytes, out UIntPtr read);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool WriteProcessMemory(IntPtr process, IntPtr address, byte[] data, UIntPtr bytes, out UIntPtr written);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool VirtualProtectEx(IntPtr process, IntPtr address, UIntPtr size, uint protection, out uint old);
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern bool FlushInstructionCache(IntPtr process, IntPtr address, UIntPtr size);
        [DllImport("kernel32.dll", SetLastError = true)] static extern uint ResumeThread(IntPtr thread);
        [DllImport("kernel32.dll")] static extern bool TerminateProcess(IntPtr process, uint code);
        [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
        [DllImport("ntdll.dll")] static extern int NtQueryInformationProcess(IntPtr process, int informationClass,
            out IntPtr information, int length, out int returned);

        static FileStream Acquire(string root)
        {
            string original = Path.Combine(root, "kknd.exe");
            foreach (var process in Process.GetProcessesByName("kknd"))
            {
                using (process)
                {
                    string filename;
                    try { filename = process.MainModule.FileName; }
                    catch (Win32Exception) { continue; }
                    catch (InvalidOperationException) { continue; }
                    if (String.Equals(filename, original, StringComparison.OrdinalIgnoreCase))
                        throw new InvalidOperationException("이 게임이 이미 실행 중입니다. 종료한 뒤 다시 실행하세요.");
                }
            }
            NativeRuntime.EnsureManagedDirectory(root);
            string path = Path.Combine(ModCatalog.DataPath(root), "session.lock");
            ModCatalog.RejectLink(path);
            return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
        }

        public static RunningGame StartOriginal(string root)
        {
            root = Path.GetFullPath(root);
            var lease = Acquire(root);
            try
            {
                var info = new ProcessStartInfo(Path.Combine(root, "kknd.exe")) { WorkingDirectory = root, UseShellExecute = false };
                bool steam;
                try { steam = NativeRuntime.Identify(root).steam; }
                catch (InvalidDataException) { steam = File.Exists(Path.Combine(root, "steam_api.dll")); }
                var values = LaunchEnvironment(steam);
                info.EnvironmentVariables.Clear();
                foreach (var pair in values) info.EnvironmentVariables[pair.Key] = pair.Value;
                return new RunningGame(Process.Start(info), lease, 0);
            }
            catch { lease.Dispose(); throw; }
        }

        // Do not pass Steam identifiers to legacy child processes or alter the parent environment.
        internal static SortedDictionary<string, string> LaunchEnvironment(bool steam)
        {
            var values = new SortedDictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            foreach (DictionaryEntry entry in Environment.GetEnvironmentVariables()) values[(string)entry.Key] = (string)entry.Value;
            if (steam) { values["SteamAppId"] = "1292170"; values["SteamGameId"] = "1292170"; }
            else { values.Remove("SteamAppId"); values.Remove("SteamGameId"); }
            return values;
        }

        // Patch only a new suspended process created from the original executable; terminate only that process on failure.
        public static RunningGame Start(RuntimePlan plan, bool hiddenForVerification = false)
        {
            string executable = Path.Combine(plan.GameRoot, "kknd.exe");
            var lease = Acquire(plan.GameRoot);
            ProcessInformation info = new ProcessInformation();
            IntPtr environment = IntPtr.Zero;
            Process process = null;
            bool resumed = false;
            try
            {
                ResourceOverrides.Recheck(plan.Resources);
                using (var source = new FileStream(executable, FileMode.Open, FileAccess.Read, FileShare.Read))
                {
                    using (var memory = new MemoryStream())
                    {
                        source.CopyTo(memory);
                        if (NativeRuntime.Hash(memory.ToArray()) != plan.SourceHash)
                            throw new IOException("준비 후 게임 파일이 바뀌었습니다. 다시 실행하세요.");
                    }
                    var values = LaunchEnvironment(plan.UseSteam);
                    string block = String.Join("\0", values.Select(x => x.Key + "=" + x.Value)) + "\0\0";
                    environment = Marshal.StringToHGlobalUni(block);
                    var startup = new StartupInfo { cb = Marshal.SizeOf(typeof(StartupInfo)) };
                    uint flags = 0x00000004 | 0x00000400;
                    if (hiddenForVerification) flags |= 0x08000000;
                    if (!CreateProcessW(executable, new StringBuilder("\"" + executable + "\""), IntPtr.Zero, IntPtr.Zero,
                        false, flags, environment, plan.GameRoot, ref startup, out info)) throw new Win32Exception();
                    NativeHook[] hooks=plan.Bundle.hooks;
                    if(plan.ReferenceImageBase!=0)
                    {
                        IntPtr peb; int returned;
                        if(NtQueryInformationProcess(info.process,26,out peb,IntPtr.Size,out returned)!=0 || peb==IntPtr.Zero)
                            throw new InvalidDataException("실제 프로세스 기준 주소를 확인하지 못했습니다.");
                        uint actual=BitConverter.ToUInt32(Read(info.process,checked((uint)peb.ToInt64())+8,4),0);
                        long shift=(long)actual-plan.ReferenceImageBase;
                        hooks=hooks.Select(x=>new NativeHook{address=checked((uint)(x.address+shift)),expected=x.expected,
                            target=x.target,kind=x.kind,replacement=x.replacement}).ToArray();
                    }
                    // Verify original bytes throughout every hook region before changing process memory.
                    foreach (var hook in hooks)
                    {
                        var expected = NativeRuntime.Unhex(hook.expected);
                        if (!Read(info.process, hook.address, expected.Length).SequenceEqual(expected))
                            throw new InvalidDataException("게임 연결 위치가 예상과 다릅니다: " + hook.address.ToString("x8"));
                    }
                    var size = (UIntPtr)(uint)plan.Code.Length;
                    IntPtr allocation = VirtualAllocEx(info.process, new IntPtr((long)plan.Bundle.codeBase), size, 0x3000, 0x40);
                    if (allocation == IntPtr.Zero) allocation = VirtualAllocEx(info.process, IntPtr.Zero, size, 0x3000, 0x40);
                    long allocated = allocation.ToInt64();
                    if (allocated <= 0 || allocated + plan.Code.Length > Int32.MaxValue) throw new Win32Exception();
                    uint address = (uint)allocated;
                    byte[] code = NativeRuntime.Relocate(plan, address);
                    SharedOptions.ConfigurePresentation(plan,code);
                    Write(info.process, address, code);
                    foreach (var hook in hooks)
                    {
                        byte[] bytes = NativeRuntime.HookBytes(hook, address);
                        uint old, ignored;
                        if (!VirtualProtectEx(info.process, new IntPtr((long)hook.address), (UIntPtr)(uint)bytes.Length, 0x40, out old))
                            throw new Win32Exception();
                        Write(info.process, hook.address, bytes);
                        if (!VirtualProtectEx(info.process, new IntPtr((long)hook.address), (UIntPtr)(uint)bytes.Length, old, out ignored))
                            throw new Win32Exception();
                    }
                    if (!FlushInstructionCache(info.process, IntPtr.Zero, UIntPtr.Zero)) throw new Win32Exception();
                    process = Process.GetProcessById(info.processId);
                    if (process.Handle == IntPtr.Zero) throw new Win32Exception();
                    if (ResumeThread(info.thread) == UInt32.MaxValue) throw new Win32Exception();
                    resumed = true;
                    return new RunningGame(process, lease, address);
                }
            }
            catch
            {
                if (!resumed && info.process != IntPtr.Zero) TerminateProcess(info.process, 1);
                if (process != null) process.Dispose();
                lease.Dispose();
                throw;
            }
            finally
            {
                if (info.thread != IntPtr.Zero) CloseHandle(info.thread);
                if (info.process != IntPtr.Zero) CloseHandle(info.process);
                if (environment != IntPtr.Zero) Marshal.FreeHGlobal(environment);
            }
        }
        static byte[] Read(IntPtr process, uint address, int length)
        {
            var bytes = new byte[length]; UIntPtr read;
            if (!ReadProcessMemory(process, new IntPtr((long)address), bytes, (UIntPtr)(uint)length, out read) || read.ToUInt64() != (ulong)length)
                throw new Win32Exception(Marshal.GetLastWin32Error(), "게임 메모리를 읽지 못했습니다: " + address.ToString("x8"));
            return bytes;
        }
        static void Write(IntPtr process, uint address, byte[] bytes)
        {
            UIntPtr written;
            if (!WriteProcessMemory(process, new IntPtr((long)address), bytes, (UIntPtr)(uint)bytes.Length, out written) ||
                written.ToUInt64() != (ulong)bytes.Length || !Read(process, address, bytes.Length).SequenceEqual(bytes))
                throw new IOException("게임 메모리 적용을 확인하지 못했습니다.");
        }
    }
}
