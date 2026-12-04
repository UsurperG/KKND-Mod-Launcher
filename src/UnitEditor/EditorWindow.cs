using System;
using System.Collections.Generic;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Windows.Forms;

namespace KKND.Mods
{
    public sealed class UnitEditorWindow : IndustrialForm
    {
        readonly string root;
        readonly ModEntry entry;
        readonly List<ModEntry> order;
        readonly EditorCatalog catalog;
        readonly Manifest draft;
        readonly ListView units;
        readonly TextBox search = new TextBox();
        readonly ComboBox owner = new ComboBox();
        readonly Button[] factions=new Button[3];
        readonly int[] lastUnit={0,1,67};
        int faction;
        readonly CheckBox changed = new CheckBox();
        EditorAssets assets;
        readonly DataGridView grid = new DataGridView();
        readonly Label heading = new Label(), summary = new Label();
        readonly TextBox notes = new TextBox {ReadOnly=true,Multiline=true,ScrollBars=ScrollBars.Vertical,BorderStyle=BorderStyle.None,BackColor=LauncherTheme.Ink};
        readonly PictureBox picture = new PictureBox();
        readonly ToolTip tips = new ToolTip();
        readonly Dictionary<int,Bitmap> icons;
        readonly string[] owners={"world","all","player","ai","ally","neutral"};
        bool loading,dirty;
        string transferStatus="";
        EditorUnit current;
        public bool Saved {get; private set;}
        internal Manifest SavedSettings {get; private set;}

        public UnitEditorWindow(string gameRoot,ModEntry selected,IEnumerable<ModEntry> ordered,bool standalone=false)
        {
            root=gameRoot;entry=selected;order=ordered.ToList();assets=EditorAssets.Acquire(root,UiScale);
            try
            {
            SuspendLayout();
            catalog=assets.Catalog;draft=EditorFixedValues.Convert(entry.Manifest,catalog);
            Version minimum;
            if(!Version.TryParse(draft.minimumLauncher,out minimum)||minimum<new Version(0,7,2))draft.minimumLauncher="0.7.2";
            if((entry.Manifest.rules ?? new RuleDefinition[0]).Any(r=>r.operation!="set"))transferStatus="기존 설정을 고정값으로 변환했습니다.\r\n저장 후 적용됩니다.";
            icons=assets.Icons;
            Text="Unit Editor";MinimumSize=new Size(P(1040),P(680));
            units=new EditorUnitList(UiScale);
            var screen=Screen.PrimaryScreen.WorkingArea.Size;ClientSize=new Size(Math.Min(P(1240),screen.Width-P(24)),Math.Min(P(820),screen.Height-P(24)));
            BackColor=LauncherTheme.Ink;ForeColor=LauncherTheme.Text;Font=new Font("맑은 고딕",9f);
            var layout=new TableLayoutPanel {ColumnCount=3,RowCount=3,Anchor=AnchorStyles.Top|AnchorStyles.Left|AnchorStyles.Right|AnchorStyles.Bottom};
            layout.SuspendLayout();
            layout.SetBounds(P(18),P(58),ClientSize.Width-P(36),ClientSize.Height-P(76));
            layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute,P(250)));layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent,100));layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute,P(200)));
            layout.RowStyles.Add(new RowStyle(SizeType.Absolute,P(94)));layout.RowStyles.Add(new RowStyle(SizeType.Percent,100));layout.RowStyles.Add(new RowStyle(SizeType.Absolute,P(74)));Controls.Add(layout);
            var filters=new TableLayoutPanel {Dock=DockStyle.Fill,RowCount=2,ColumnCount=1};
            search.Dock=DockStyle.Fill;search.AccessibleName="이름 또는 ID 검색";tips.SetToolTip(search,"한국어·영어 이름 또는 종류 ID 검색");
            changed.Text="변경한 종류만";changed.AutoSize=true;filters.Controls.Add(search);filters.Controls.Add(changed);layout.Controls.Add(filters,0,0);
            var header=new Panel {Dock=DockStyle.Fill};picture.SetBounds(P(5),P(5),P(76),P(76));picture.SizeMode=PictureBoxSizeMode.Zoom;
            heading.SetBounds(P(92),P(5),P(470),P(70));heading.Anchor=AnchorStyles.Left|AnchorStyles.Top|AnchorStyles.Right;
            heading.Font=new Font(Font.FontFamily,13,FontStyle.Bold);heading.ForeColor=LauncherTheme.Brass;header.Controls.AddRange(new Control[]{picture,heading});layout.Controls.Add(header,1,0);
            var scope=new FlowLayoutPanel {Dock=DockStyle.Fill,FlowDirection=FlowDirection.TopDown,WrapContents=false};
            scope.Controls.Add(new Label {Text="적용 대상",AutoSize=true});owner.DropDownStyle=ComboBoxStyle.DropDownList;owner.Width=P(184);
            owner.Items.AddRange(new object[]{"전체 (동맹·중립 포함)","플레이어 + 적 AI","플레이어","적 AI","동맹·기타 소유자","중립"});owner.SelectedIndex=0;
            scope.Controls.Add(owner);scope.Controls.Add(new Label {Text=catalog.Profile.steam?"연결: Steam Xtreme":"연결: 구버전 정식판",AutoSize=true,ForeColor=LauncherTheme.Green});layout.Controls.Add(scope,2,0);
            scope.Controls.Add(new Label {Text="생산 티어: 대상별 적용",AutoSize=true,ForeColor=LauncherTheme.Brass});
            units.Dock=DockStyle.Fill;units.View=View.Details;units.FullRowSelect=true;units.MultiSelect=false;units.HideSelection=false;units.ShowItemToolTips=true;
            units.BackColor=LauncherTheme.Panel;units.ForeColor=LauncherTheme.Text;units.Columns.Add("종류",P(225));
            // Keep faction-list widths fixed and wrap long names within rows.
            units.SizeChanged+=delegate {units.Columns[0].Width=Math.Max(P(120),units.ClientSize.Width-SystemInformation.VerticalScrollBarWidth-2);};
            units.SmallImageList=assets.Images;
            var left=new TableLayoutPanel {Dock=DockStyle.Fill,RowCount=2,ColumnCount=1,Margin=Padding.Empty};
            left.RowStyles.Add(new RowStyle(SizeType.Percent,100));left.RowStyles.Add(new RowStyle(SizeType.Absolute,P(42)));
            left.Controls.Add(units,0,0);
            var tabs=new TableLayoutPanel {Dock=DockStyle.Fill,ColumnCount=3,RowCount=1,Margin=Padding.Empty};
            string[] names={"서바이버","돌연변이","테크벙커"};
            for(int i=0;i<3;i++)
            {
                int factionIndex=i;tabs.ColumnStyles.Add(new ColumnStyle(SizeType.Percent,100f/3));
                factions[i]=new MetalButton {Name="faction"+i,Text=names[i],Dock=DockStyle.Fill,Margin=new Padding(P(1),P(4),P(1),P(2)),Primary=i==0};
                factions[i].Click+=delegate {SelectFaction(factionIndex);};tabs.Controls.Add(factions[i],i,0);
            }
            left.Controls.Add(tabs,0,1);layout.Controls.Add(left,0,1);
            grid.Dock=DockStyle.Fill;grid.BackgroundColor=LauncherTheme.Panel;grid.BorderStyle=BorderStyle.None;grid.RowHeadersVisible=false;
            grid.AllowUserToAddRows=grid.AllowUserToDeleteRows=grid.AllowUserToResizeRows=false;grid.AutoGenerateColumns=false;grid.RowTemplate.Height=P(34);
            grid.DefaultCellStyle.BackColor=LauncherTheme.Panel;grid.DefaultCellStyle.ForeColor=LauncherTheme.Text;
            grid.DefaultCellStyle.SelectionBackColor=Color.FromArgb(74,67,44);grid.EnableHeadersVisualStyles=false;
            grid.ColumnHeadersDefaultCellStyle.BackColor=Color.FromArgb(45,46,34);grid.ColumnHeadersDefaultCellStyle.ForeColor=LauncherTheme.Brass;
            grid.Columns.Add(new DataGridViewTextBoxColumn {Name="stat",HeaderText="능력치",ReadOnly=true,Width=P(145)});
            grid.Columns.Add(new DataGridViewTextBoxColumn {Name="base",HeaderText="원본",ReadOnly=true,Width=P(56)});
            grid.Columns.Add(new DataGridViewTextBoxColumn {Name="value",HeaderText="고정값",Width=P(110)});
            grid.Columns.Add(new DataGridViewTextBoxColumn {Name="total",HeaderText="변경 값",ReadOnly=true,AutoSizeMode=DataGridViewAutoSizeColumnMode.Fill,MinimumWidth=P(66)});
            layout.Controls.Add(grid,1,1);
            var right=new TableLayoutPanel {Dock=DockStyle.Fill,RowCount=2};right.RowStyles.Add(new RowStyle(SizeType.Percent,45));right.RowStyles.Add(new RowStyle(SizeType.Percent,55));
            summary.Dock=DockStyle.Fill;summary.Padding=new Padding(10);notes.Dock=DockStyle.Fill;notes.Padding=new Padding(10);notes.ForeColor=LauncherTheme.Muted;
            notes.Text="입력한 수치를 고정값으로 적용합니다. 빈칸은 해당 항목을 변경하지 않습니다.\r\n\r\n저장하면 다음 게임 실행에 자동으로 반영됩니다.\r\n\r\n고정값 뒤의 모드 보정도 계속 적용됩니다. 변경 값은 편집값을 적용한 상태의 미리보기입니다.\r\n\r\n시간은 낮을수록 빠릅니다. 명중 기준은 실제 명중 확률과 다릅니다.\r\n\r\n원본 가격은 처치 경험치·사망 환급 기준으로 유지됩니다.";
            right.Controls.Add(summary);right.Controls.Add(notes);layout.Controls.Add(right,2,1);
            var buttons=new FlowLayoutPanel {Dock=DockStyle.Fill,FlowDirection=FlowDirection.RightToLeft,Padding=new Padding(0,18,0,0)};
            var save=new MetalButton {Text="저장",Width=P(110),Height=P(38),Primary=true};var cancel=new MetalButton {Text="취소",Width=P(100),Height=P(38)};
            var reset=new MetalButton {Text="선택 종류 초기화",Width=P(155),Height=P(38)};var resetAll=new MetalButton {Text="전체 변경 초기화",Width=P(155),Height=P(38)};
            var export=new MetalButton {Name="exportUnits",Text="내보내기",Width=P(95),Height=P(38)};
            var import=new MetalButton {Name="importUnits",Text="불러오기",Width=P(95),Height=P(38)};
            buttons.Controls.AddRange(new Control[]{save,cancel,reset,resetAll});layout.Controls.Add(buttons,0,2);layout.SetColumnSpan(buttons,3);
            buttons.Controls.AddRange(new Control[]{export,import});
            tips.SetToolTip(export,"검색과 적용 대상에 관계없이 현재의 전체 편집값을 별도 파일로 내보냅니다.");
            tips.SetToolTip(import,"내보낸 파일의 전체 편집값을 불러옵니다. 저장 전까지 게임 설정에 적용하지 않습니다.");
            export.Click+=delegate {ExportDraft();};import.Click+=delegate {ImportDraft();};
            save.Click+=delegate {SaveDraft();};cancel.Click+=delegate {Close();};
            reset.Click+=delegate { if(current!=null) { draft.rules=draft.rules.Where(r=>r.unitType!=current.Id).ToArray();dirty=true;ShowUnit();UpdateSummary(); } };
            resetAll.Click+=delegate {if(LauncherLocale.Confirm(this,"모든 편집 규칙을 제거할까요?","전체 변경 초기화",MessageBoxButtons.YesNo)==DialogResult.Yes)
                {draft.rules=new RuleDefinition[0];dirty=true;ShowUnit();UpdateSummary();}};
            search.TextChanged+=delegate {Populate();};changed.CheckedChanged+=delegate {Populate();};
            units.SelectedIndexChanged+=delegate {if(units.SelectedItems.Count!=0){current=(EditorUnit)units.SelectedItems[0].Tag;ShowUnit();}};
            owner.SelectedIndexChanged+=delegate {ShowUnit();};
            grid.CellEndEdit+=EditCell;grid.DataError+=delegate(object s,DataGridViewDataErrorEventArgs e){e.ThrowException=false;};
            FormClosing+=delegate(object s,FormClosingEventArgs e) {if(dirty && LauncherLocale.Confirm(this,"저장하지 않은 변경을 버릴까요?","Unit Editor",MessageBoxButtons.YesNo)!=DialogResult.Yes)e.Cancel=true;};
            layout.ResumeLayout(true);ResumeLayout(true);
            Populate();UpdateSummary();
            }
            catch {Dispose();throw;}
        }

        // Retain shared images until the last window closes instead of freeing them per window.
        protected override void Dispose(bool disposing)
        {
            var previous=disposing ? assets : null;if(disposing)assets=null;
            try {base.Dispose(disposing);}
            finally {if(disposing){tips.Dispose();if(previous!=null)previous.Release();}}
        }

        internal void SelectFaction(int selected)
        {
            if(selected<0||selected>2)throw new ArgumentOutOfRangeException("selected");
            if(current!=null)lastUnit[faction]=current.Id;
            faction=selected;
            for(int i=0;i<3;i++){((MetalButton)factions[i]).Primary=i==faction;factions[i].Invalidate();}
            Populate(lastUnit[faction]);
        }

        void Populate(int selected=-1)
        {
            if(loading)return;loading=true;int previous=selected>=0?selected:current==null?-1:current.Id;units.BeginUpdate();units.Items.Clear();
            string q=search.Text.Trim();
            foreach(var u in catalog.Units.Where(u=>(u.Faction==faction || u.Faction<0 && faction<2) &&
                (!changed.Checked||draft.rules.Any(r=>r.unitType==u.Id)) && (q.Length==0||u.ToString().IndexOf(q,StringComparison.OrdinalIgnoreCase)>=0))
                .OrderBy(u=>u.Special).ThenBy(u=>u.Id))
            {
                var row=new ListViewItem(u.ToString()) {Tag=u,ImageKey=u.Id.ToString(),ToolTipText=u.ToString()+"\r\n"+u.Group};
                units.Items.Add(row);if(u.Id==previous)row.Selected=true;
            }
            if(units.SelectedItems.Count==0 && units.Items.Count>0)units.Items[0].Selected=true;
            current=units.SelectedItems.Count==0?null:(EditorUnit)units.SelectedItems[0].Tag;
            units.EndUpdate();loading=false;ShowUnit();
        }

        void ShowUnit()
        {
            if(loading)return;loading=true;grid.Rows.Clear();
            if(current!=null)
            {
#if ENGLISH
            heading.Text=current.Name+"\r\n"+current.Group+"  #"+current.Id;
#else
            heading.Text=current.Korean+"\r\n"+current.Name+"  #"+current.Id;
#endif
            picture.Image=icons.ContainsKey(current.Id)?icons[current.Id]:null;
                string scope=owners[owner.SelectedIndex];
                for(int stat=0;stat<EditorStats.Count;stat++)
                {
                    if(stat>=3&&stat<=5)continue;
                    var rule=draft.rules.LastOrDefault(r=>r.unitType==current.Id&&r.stat==EditorStats.Names[stat]&&(r.owner ?? "all")==scope);
                    int row=grid.Rows.Add(EditorStats.Labels[stat],current.Values[stat],rule==null?"":rule.value.ToString(CultureInfo.CurrentCulture),"");
                    var line=grid.Rows[row];line.Tag=stat;
                    line.Cells["stat"].ToolTipText=stat==6?"엔진의 이동 기준값입니다. 높을수록 빠릅니다.":stat==7?"원본 시야 기준값입니다. 게임은 최소 128 기준으로 시야를 계산합니다.":
                        stat==8?"원본 좌표 기준입니다. 지형 한 칸은 32입니다.":stat==10||stat==11||stat==12?"시뮬레이션 틱 단위입니다. 낮을수록 빠릅니다.":stat==1?"보병·차량·건물 피해 세 값에 공통 규칙을 적용합니다. 원본과 미리보기는 보병 피해 기준입니다.":"";
                    if(!current.Supports(stat)) {line.ReadOnly=true;line.DefaultCellStyle.ForeColor=LauncherTheme.Muted;line.Cells["base"].Value="—";
                        line.Cells["value"].Value="";line.Cells["stat"].ToolTipText="이 종류는 해당 기능을 사용하지 않습니다.";}
                    else if(stat==18)line.Cells["stat"].ToolTipText="생산 티어는 1~5 정수입니다. 선택한 적용 대상의 생산 시설 단계로 판단합니다.";
                    line.Cells["value"].ToolTipText="입력한 수치를 고정값으로 적용합니다. 입력을 비우면 해당 항목의 변경을 해제합니다.";
                }
            }
            else {heading.Text="검색 결과 없음";picture.Image=null;}
            loading=false;Preview();
        }

        // A cell edit replaces only explicit rules for that owner and unit type.
        void EditCell(object sender,DataGridViewCellEventArgs e)
        {
            if(loading||current==null||e.RowIndex<0)return;
            var row=grid.Rows[e.RowIndex];int stat=(int)row.Tag;if(!current.Supports(stat))return;
            string input=Convert.ToString(row.Cells["value"].Value),scope=owners[owner.SelectedIndex];
            var rules=draft.rules.ToList();rules.RemoveAll(r=>r.unitType==current.Id&&r.stat==EditorStats.Names[stat]&&(r.owner ?? "all")==scope);
            if(!String.IsNullOrWhiteSpace(input))
            {
                decimal value;
                if(!Decimal.TryParse(input,NumberStyles.Number,CultureInfo.CurrentCulture,out value))
                {row.ErrorText="입력에 숫자를 적으세요.";return;}
                var rule=new RuleDefinition {stat=EditorStats.Names[stat],unitType=current.Id,owner=scope,operation="set",value=value};
                var test=UnitEditorStore.Clone(draft);test.rules=rules.Concat(new[]{rule}).ToArray();
                try {ModCatalog.Validate(test);if(value<EditorStats.Minimum[stat]||value>EditorStats.Maximum[stat])throw new InvalidDataException("허용 범위를 벗어났습니다.");}
                catch(Exception error) {row.ErrorText=error.Message;return;}rules.Add(rule);
            }
            draft.rules=rules.ToArray();row.ErrorText="";dirty=true;Preview();UpdateSummary();
        }

        void Preview()
        {
            if(current==null)return;
            string role=owners[owner.SelectedIndex];if(role=="world"||role=="all")role="player";
            var mine=new ModEntry(entry.Folder,draft,null) {Enabled=true};
            var mods=order.Select(x=>x.Manifest!=null&&x.Manifest.id==entry.Manifest.id?mine:x).ToArray();
            foreach(DataGridViewRow row in grid.Rows)
            {
                int stat=(int)row.Tag;if(!current.Supports(stat))continue;
                var snapshot=new StatSnapshot(EditorStats.Names[stat==1 ? 14 : stat],current.Values[stat],current.Id,role);
                row.Cells["total"].Value=ModifierEngine.Evaluate(snapshot,mods.Where(x=>x.Error==null)).FinalValue;
                row.Cells["total"].ToolTipText="전체/복합 범위는 플레이어 기준 미리보기. 적/동맹/중립 결과는 해당 적용 대상을 선택해 확인하세요.";
            }
        }
        void UpdateSummary()
        {summary.Text="변경 항목  "+draft.rules.Length+"개\r\n변경 종류  "+draft.rules.Where(r=>r.unitType.HasValue).Select(r=>r.unitType.Value).Distinct().Count()+"개\r\n\r\n저장하면 자동 적용\r\n\r\n"+(transferStatus.Length==0 ? current==null ? "" : current.Group : transferStatus);}

        // Commit the active cell too; block both saving and exporting if validation fails.
        void CommitGrid()
        {
            if(!grid.EndEdit() || grid.Rows.Cast<DataGridViewRow>().Any(r=>r.ErrorText.Length>0))
                throw new InvalidDataException("오류가 있는 입력을 수정하거나 입력을 비워 주세요.");
        }

        internal void ExportFile(string path)
        {
            CommitGrid();EditorTransfer.Write(path,draft,catalog);
            transferStatus="내보냄: "+Path.GetFileName(path);UpdateSummary();tips.SetToolTip(summary,Path.GetFullPath(path));
        }

        internal UnitEditorTransfer ReadImport(string path)
        {
            var data=EditorTransfer.Read(path,catalog);
            var candidate=UnitEditorStore.Clone(draft);candidate.rules=data.rules;
            ValidateCombination(candidate);
            return data;
        }

        // Preserve enabled state and mod order while replacing edited rules with validated file contents.
        internal void ApplyImport(UnitEditorTransfer data,string path)
        {
            var candidate=UnitEditorStore.Clone(draft);candidate.rules=data.rules;
            draft.rules=UnitEditorStore.Clone(candidate).rules;dirty=true;
            transferStatus="불러옴: "+Path.GetFileName(path)+"\r\n저장 후 적용됩니다.";
            Populate();UpdateSummary();tips.SetToolTip(summary,Path.GetFullPath(path));
        }

        void ValidateCombination(Manifest candidate)
        {
            ModCatalog.Validate(candidate);var mine=new ModEntry(entry.Folder,candidate,null) {Enabled=true};
            NativeRuntime.Prepare(root,order.Select(x=>x.Manifest!=null&&x.Manifest.id==entry.Manifest.id?mine:x),false);
        }

        void ExportDraft()
        {
            try
            {
                CommitGrid();
                using(var dialog=new SaveFileDialog {Title="유닛 편집값 내보내기",Filter="KKND 유닛 편집 파일 (*.kkndunits.json)|*.kkndunits.json",
                    DefaultExt="kkndunits.json",AddExtension=true,FileName="UnitEdits.kkndunits.json",OverwritePrompt=true,RestoreDirectory=true})
                    if(dialog.ShowDialog(this)==DialogResult.OK)ExportFile(dialog.FileName);
            }
            catch(Exception error){ThemeDialog.ShowMessage(this,"내보내기 실패",error.Message);}
        }

        void ImportDraft()
        {
            try
            {
                using(var dialog=new OpenFileDialog {Title="유닛 편집값 불러오기",Filter="KKND 유닛 편집 파일 (*.kkndunits.json)|*.kkndunits.json|JSON 파일 (*.json)|*.json",
                    CheckFileExists=true,Multiselect=false,RestoreDirectory=true})
                {
                    if(dialog.ShowDialog(this)!=DialogResult.OK)return;
                    var data=ReadImport(dialog.FileName);
                    if((dirty || draft.rules.Length>0) && LauncherLocale.Confirm(this,
                        "현재 편집값 전체를 파일의 "+data.rules.Length+"개 항목으로 교체할까요?\r\n저장 전까지 게임 설정은 바뀌지 않습니다.",
                        "유닛 편집값 불러오기",MessageBoxButtons.YesNo,MessageBoxIcon.Question,MessageBoxDefaultButton.Button2)!=DialogResult.Yes)return;
                    ApplyImport(data,dialog.FileName);
                }
            }
            catch(Exception error){ThemeDialog.ShowMessage(this,"불러오기 실패",error.Message);}
        }
        void SaveDraft()
        {
            try
            {
                CommitGrid();ModCatalog.Validate(draft);
                if(draft.rules.Length>0)ValidateCombination(draft);
                // Use saved edits automatically; clearing all changes returns to original execution.
                draft.editorEnabled=draft.rules.Length>0;
                UnitEditorStore.Save(entry.Folder,draft);SavedSettings=UnitEditorStore.Clone(draft);dirty=false;Saved=true;Close();
            }
            catch(Exception error) {ThemeDialog.ShowMessage(this,"저장 실패",error.Message);}
        }
    }
}
