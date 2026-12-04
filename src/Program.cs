using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Threading.Tasks;
using System.Windows.Forms;

[assembly: AssemblyTitle("KKND Mod Launcher")]
#if CONTENT_API
[assembly: AssemblyVersion("0.9.5.0")]
[assembly: AssemblyFileVersion("0.9.5.0")]
#elif MOD_PLATFORM
[assembly: AssemblyVersion("0.6.0.0")]
[assembly: AssemblyFileVersion("0.6.0.0")]
#elif UNIT_EDITOR
[assembly: AssemblyVersion("0.5.0.0")]
[assembly: AssemblyFileVersion("0.5.0.0")]
#elif ENTITY_API_1
[assembly: AssemblyVersion("0.4.0.0")]
[assembly: AssemblyFileVersion("0.4.0.0")]
#else
[assembly: AssemblyVersion("0.3.1.0")]
[assembly: AssemblyFileVersion("0.3.1.0")]
#endif

namespace KKND.Mods
{
    internal static class Program
    {
        [STAThread]
        static void Main()
        {
            LauncherLocale.Initialize();
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            string root = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
            LauncherTheme.UseGameArtwork(root);
            Application.Run(new LauncherForm(root));
        }
    }

    public sealed partial class LauncherForm : IndustrialForm
    {
        readonly string gameRoot;
        readonly ListView list;
        readonly BriefingText details;
        readonly Label status;
        readonly Button launch, up, down, edit;
        List<ModEntry> entries = new List<ModEntry>();
        List<ModEntry> configuredEntries = new List<ModEntry>();
        bool populating, loaded, preparing;
        RunningGame running;
        readonly Timer watch = new Timer { Interval = 500 };

        public LauncherForm(string root) : this(root,true) { }
        public LauncherForm(string root,bool installDefaults)
        {
            gameRoot = Path.GetFullPath(root);
            if(installDefaults)UnitEditorStore.Ensure(gameRoot);
            Text = "KKND Mod Launcher";
            MinimumSize = new Size(P(920), P(620));
            var available = Screen.PrimaryScreen.WorkingArea.Size;
            ClientSize = new Size(Math.Min(P(1040), available.Width - P(24)), Math.Min(P(700), available.Height - P(24)));
            Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location);
            list = new ModListView(UiScale) { TabIndex = 0, AccessibleName = "모드 목록과 적용 순서" };
            up = new MetalButton { Text = "위로", TabIndex = 1 };
            down = new MetalButton { Text = "아래로", TabIndex = 2 };
            var refresh = new MetalButton { Name = "refresh", Text = "새로고침", TabIndex = 3 };
            var verify = new MetalButton { Name = "verify", Text = "모드 검사", TabIndex = 4 };
            edit = new MetalButton {Name="editor",Text="유닛 에디터 실행",TabIndex=5,AccessibleName="유닛 에디터 실행"};
            details = new BriefingText { TabStop = false };
            status = new Label { BackColor = LauncherTheme.Ink, ForeColor = LauncherTheme.Muted, AutoEllipsis = true, TextAlign = ContentAlignment.MiddleLeft };
            launch = new MetalButton { Primary = true, Text = "게임 실행", TabIndex = 6, Font = new Font(Font, FontStyle.Bold) };
            Controls.AddRange(new Control[] { list, up, down, refresh, verify, edit, details, status, launch });
            edit.Click+=delegate {OpenUnitEditor();};
            list.ItemCheck += ChangeCheck;
            list.SelectedIndexChanged += delegate { ShowDetails(); UpdateButtons(); };
            up.Click += delegate { MoveSelected(-1); };
            down.Click += delegate { MoveSelected(1); };
            refresh.Click += delegate { Reload(); };
            verify.Click += delegate { VerifySelection(); };
            launch.Click += delegate { StartGame(); };
            watch.Tick += delegate
            {
                if (running != null && running.Process.HasExited)
                {
                    watch.Stop(); running.Dispose(); running = null;
                    SetEditingEnabled(true);
                    UpdateButtons();
                }
            };
            FormClosing += delegate(object sender, FormClosingEventArgs e)
            {
                if (preparing || (running != null && !running.Process.HasExited))
                { e.Cancel = true; WindowState = FormWindowState.Minimized; }
                else { if (running != null) running.Dispose(); watch.Dispose(); }
            };
            FormClosed+=delegate {EditorAssets.Clear();};
            PerformLayout(); Reload();
        }

        void Reload()
        {
            try
            {
                configuredEntries = ModCatalog.LoadOrdered(gameRoot);
                // Separate the editor from the mod list while preserving existing rules' application position and enabled state.
                foreach(var editor in configuredEntries.Where(IsUnitEditor))
                    if(editor.Manifest!=null && editor.Manifest.editorEnabled.HasValue)editor.Enabled=editor.Manifest.editorEnabled.Value;
                entries = configuredEntries.Where(x=>!IsUnitEditor(x)).ToList();
                loaded = true;
                Populate(entries.Count > 0 ? 0 : -1);
                ShowDetails(); UpdateButtons();
            }
            catch (Exception error)
            {
                loaded = false;
                launch.Enabled = up.Enabled = down.Enabled = list.Enabled = edit.Enabled = false;
                Controls["verify"].Enabled=false;
                details.Text = String.Empty;
                status.Text = "설정을 읽지 못했습니다. 파일을 확인한 뒤 새로고침하세요."+Environment.NewLine+error.Message;
            }
        }

        bool IsUnitEditor(ModEntry entry)
        { return String.Equals(entry.Folder,UnitEditorStore.Folder(gameRoot),StringComparison.OrdinalIgnoreCase); }

        // Open the built-in editor independently of mod selection.
        void OpenUnitEditor()
        {
            if(!loaded || running!=null || preparing)return;
            try
            {
                var editor=configuredEntries.FirstOrDefault(IsUnitEditor);
                if(editor==null) {UnitEditorStore.Ensure(gameRoot);Reload();editor=configuredEntries.FirstOrDefault(IsUnitEditor);}
                if(editor==null || editor.Error!=null)throw new InvalidDataException(editor==null ? "유닛 에디터 설정을 읽지 못했습니다." : editor.Error);
                using(var window=new UnitEditorWindow(gameRoot,editor,configuredEntries,true))
                {
                    window.ShowDialog(this);
                    if(window.Saved)
                    {
                        // Saving only editor settings must not reread all other mods and large module files.
                        int at=configuredEntries.IndexOf(editor);
                        configuredEntries[at]=new ModEntry(editor.Folder,window.SavedSettings,null) {Enabled=window.SavedSettings.editorEnabled==true};
                        ShowDetails();UpdateButtons();
                    }
                }
            }
            catch(Exception error){ThemeDialog.ShowMessage(this,"편집기 열기 실패",error.Message);}
        }

        void Populate(int selected)
        {
            populating = true;
            list.BeginUpdate();
            try
            {
                list.Enabled = true;
                list.Items.Clear();
                foreach (var entry in entries)
                {
                    var row = new ListViewItem(entry.Name) { Tag = entry, Checked = entry.Enabled };
                    row.SubItems.Add(entry.Manifest == null ? "" : entry.Manifest.version);
                    row.SubItems.Add(entry.Error == null ? entry.Enabled ? "활성" : "대기" : "설정 오류");
                    row.SubItems.Add(MultiplayerCompatibility.Label(entry));
                    // Show multiplayer restrictions only in the status cell, keeping them out of mod descriptions.
                    row.SubItems[3].Tag=MultiplayerCompatibility.Status(entry)=="supported" ? null : MultiplayerCompatibility.Hint(entry);
                    if (entry.Error != null) row.ForeColor = LauncherTheme.Red;
                    list.Items.Add(row);
                }
                if (selected >= 0 && selected < list.Items.Count)
                { list.Items[selected].Selected = true; list.Items[selected].Focused = true; list.EnsureVisible(selected); }
            }
            finally { list.EndUpdate(); populating = false; }
        }

        void ChangeCheck(object sender, ItemCheckEventArgs e)
        {
            if (populating) return;
            var entry = entries[e.Index];
            if (entry.Error != null) { e.NewValue = CheckState.Unchecked; return; }
            bool previous = entry.Enabled;
            entry.Enabled = e.NewValue == CheckState.Checked;
            try { ModCatalog.SaveOrder(gameRoot, configuredEntries); }
            catch (Exception error)
            {
                entry.Enabled = previous; e.NewValue = e.CurrentValue;
                ThemeDialog.ShowMessage(this, "설정 저장 실패", error.Message);
            }
            list.Items[e.Index].SubItems[2].Text = entry.Enabled ? "활성" : "대기";
            list.Invalidate();
            UpdateButtons();
        }

        void MoveSelected(int direction)
        {
            if (list.SelectedIndices.Count == 0) return;
            int from = list.SelectedIndices[0], to = from + direction;
            if (to < 0 || to >= entries.Count) return;
            var moved = entries[from];
            entries.RemoveAt(from); entries.Insert(to, moved);
            try
            {
                // Preserve the hidden editor settings' existing position when external mods move.
                int next=0;var ordered=configuredEntries.Select(x=>IsUnitEditor(x) ? x : entries[next++]).ToList();
                ModCatalog.SaveOrder(gameRoot,ordered);configuredEntries=ordered;
            }
            catch (Exception error)
            {
                entries.RemoveAt(to); entries.Insert(from, moved);
                ThemeDialog.ShowMessage(this, "순서 저장 실패", error.Message);
                return;
            }
            Populate(to); UpdateButtons();
        }

        void ShowDetails()
        {
            if (list.SelectedIndices.Count == 0)
            {
                details.Text = String.Empty;
                return;
            }
            var selected = entries[list.SelectedIndices[0]];
            // Display only the selected mod's authored description; leave the area blank when absent.
            details.Text = selected.Manifest==null ? String.Empty : selected.Manifest.description ?? String.Empty;
        }

        void UpdateButtons()
        {
            int selected = list.SelectedIndices.Count == 0 ? -1 : list.SelectedIndices[0];
            bool editable = loaded && running == null && !preparing;
            Controls["verify"].Enabled=editable;
            edit.Enabled=editable && File.Exists(Path.Combine(gameRoot,"kknd.exe"));
            Invalidate();
            up.Enabled = editable && selected > 0;
            down.Enabled = editable && selected >= 0 && selected < entries.Count - 1;
            launch.Enabled = false;
            if (!editable) return;
            try { ModCatalog.ValidateSelection(configuredEntries); }
            catch (Exception error) { status.Text = error.Message; return; }
            int enabled = entries.Count(x => x.Enabled);
            bool editorEnabled=configuredEntries.Any(x=>IsUnitEditor(x)&&x.Enabled);
            launch.Text = enabled>0 ? "선택한 모드로 실행" : editorEnabled ? "편집값 적용해 실행" : "게임 실행";
            if (!File.Exists(Path.Combine(gameRoot, "kknd.exe")))
            {
                status.Text = "이 런처와 Mods 폴더를 kknd.exe가 있는 게임 폴더에 넣으세요.";
                return;
            }
            try { NativeRuntime.Identify(gameRoot); }
            catch (Exception error) { status.Text = error.Message; return; }
            launch.Enabled = true;
            status.Text = (enabled>0 ? enabled+"개 모드 선택됨" : "활성 모드 없음")+
                (editorEnabled ? " · 유닛 편집값 적용" : "")+"\r\n현재 구성의 전용 저장 폴더를 사용합니다.";
        }

        async void StartGame(bool multiplayer=false)
        {
            if (!loaded || running != null || preparing) return;
            // Prevent duplicate launches and window closure during preparation; restore controls after failure.
            preparing = true;
            SetEditingEnabled(false);
            status.Enabled = true; status.Text = "게임과 선택한 모드를 준비하고 있습니다.";
            try
            {
                // Apply original-feature extensions through the shared runtime even with no external mods.
                running = await Task.Run(() => GameLaunch.Start(NativeRuntime.Prepare(gameRoot, configuredEntries, true,multiplayer)));
                status.Text = "게임 실행 중 · 종료 후 모드 구성을 변경할 수 있습니다.";
                watch.Start();
            }
            catch (Exception error)
            {
                LauncherDiagnostics.Failed(gameRoot,error);
                ThemeDialog.ShowMessage(this, "게임 실행 실패", error.Message);
                SetEditingEnabled(true);
            }
            finally
            {
                preparing = false;
                if (running == null) UpdateButtons();
            }
        }

        // Use the same preparation path as launch to report mod errors without starting the game.
        async void VerifySelection()
        {
            if(!loaded || running!=null || preparing)return;
            preparing=true;SetEditingEnabled(false);status.Text="선택한 모드의 호환성과 파일을 검사하고 있습니다.";
            try
            {
                var plan=await Task.Run(()=>NativeRuntime.Prepare(gameRoot,configuredEntries,true));
                ThemeDialog.ShowMessage(this,"모드 검사 완료",LauncherDiagnostics.Summary(plan));
            }
            catch(Exception error)
            {
                LauncherDiagnostics.Failed(gameRoot,error);
                ThemeDialog.ShowMessage(this,"모드 검사 실패",error.Message);
            }
            finally { preparing=false;SetEditingEnabled(true);UpdateButtons(); }
        }
    }
}
