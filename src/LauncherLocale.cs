using System;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

namespace KKND.Mods
{
    internal static class LauncherLocale
    {
        public static void Initialize()
        {
#if ENGLISH
            // The English build uses English conventions for number formatting and common file dialogs too.
            Thread.CurrentThread.CurrentCulture=CultureInfo.GetCultureInfo("en-US");
            Thread.CurrentThread.CurrentUICulture=CultureInfo.GetCultureInfo("en-US");
            SetThreadUILanguage(0x0409);
#endif
        }

        public static DialogResult Confirm(IWin32Window owner,string message,string title,MessageBoxButtons buttons,
            MessageBoxIcon icon=MessageBoxIcon.None,MessageBoxDefaultButton defaultButton=MessageBoxDefaultButton.Button1)
        {
#if ENGLISH
            // Request English default confirmation buttons even on Korean Windows.
            return (DialogResult)MessageBoxEx(owner==null?IntPtr.Zero:owner.Handle,message,title,
                (uint)((int)buttons|(int)icon|(int)defaultButton),0x0409);
#else
            return MessageBox.Show(owner,message,title,buttons,icon,defaultButton);
#endif
        }
#if ENGLISH
        [DllImport("kernel32.dll")] static extern ushort SetThreadUILanguage(ushort language);
        [DllImport("user32.dll",EntryPoint="MessageBoxExW",CharSet=CharSet.Unicode)]
        static extern int MessageBoxEx(IntPtr owner,string message,string title,uint flags,ushort language);
#endif
    }
}
