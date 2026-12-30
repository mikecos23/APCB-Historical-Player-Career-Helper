using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Security.Cryptography;
using System.Windows.Forms;
[assembly:AssemblyTitle("APCB Career Helper")]
[assembly:AssemblyProduct("APCB Historical Player Career Helper")]
[assembly:AssemblyVersion("2.10.12.6")]
[assembly:AssemblyFileVersion("2.10.12.6")]
internal static class Launcher {
    private const string Title = "APCB Career Helper 2.10.12.6";
    private const string Extract = "Right-click the full ZIP in Windows and choose Extract All. Open the baseball icon in the new folder. Keep Application and Data together.";
    private static int Problem(string message) {
        MessageBox.Show(message, Title, MessageBoxButtons.OK, MessageBoxIcon.Warning);
        return 1;
    }
    internal static string Inspect(string root, string cache, Action<string> progress) {
        string app = Path.Combine(root,"Application");
        if (!Directory.Exists(app) || !Directory.Exists(Path.Combine(root,"Data")))
            return "The helper needs both the Application and Data folders next to the baseball icon.";
        string[] prior = new string[0];
        try {
            if (new FileInfo(cache).Length < 16384) prior = File.ReadAllLines(cache);
        } catch (IOException) {} catch (UnauthorizedAccessException) {}
        var stamps = new System.Collections.Generic.List<string>();
        using (var hash = SHA256.Create()) {
            var entries = new string[] {
                "Application/CareerUI.dll|68096|81128B7CCA37A6A47C350E4DF182AA66FC9EC765DE398F758C8D144AFA439AB8",
                "Application/Launch.ps1|2307|742F19999D155A70EF7FA47D59E15D5F3085750C62444B243A9508253F4690E2",
                "Application/Card.ps1|511866|D03774DB0D8147DBF2BA4D40BD50C78716BB0FB69232F9935CD5A9409216D177",
                "Application/Games.ps1|110779|909FE5FA6E07CDFC9946C5810BBA1B69AFD66140D4BBC2CAF177B35B4472770D",
                "Application/CardHeading.ps1|18625|5AA3EC2DEF476940B017F1EE253EFBDE30D483C1E203941DCA85A4AF4D81B1C9",
                "Application/DataFolder.ps1|4933|DEA39D5713DF55B962E415A6EA4438F5E891CDB2FEDF731E42A1890A250A6765",
                "Data/AwardIcons.png|46751|02F5DD5688AEE46B78FD1753CC30C1B1B2E7138C892CC516F7EDAA9D99DC9A77",
                "Data/Trophies.png|1103223|EF7B3BEE825911A853B397CD380489EE7EB600240C734C03C6D3809ACF93809D",
                "Data/award-voting.zip|501058|F7C04CCE1089514A07E3280C47A6965656C262C1F6782CE56744231D5CF5521D",
                "Data/bio-extras.json|224371|286673783950713AC22DB089EB5271A3823B2C3981D5EB441FDEFA457573DD7E",
                "Data/bio-notes.zip|4900712|9D5BA0365DE752D3E462104DACF4F3E85278C0CE40FAAE80978D77B6036F6EA9",
                "Data/career-teams.zip|27684288|D752DE13B3FA852BE8955D59064681553551A2993D38511ED743901D53EF7EF2",
                "Data/championship-clubs.json|56408|AD776AE6FC0517C532732B7035F3854A95A451C8E9D0636E35013AE507B08DC1",
                "Data/field-extras.json|410192|401C40B74DE86E8BC4E2115FE21041934733587F9574F2C12FA76572C0205308",
                "Data/game-logs.zip|10757299|E4577889D4E5CA9FF6FA1CE4AD5A2A333A71FFF4E675AE526B5A8772529EA69A",
                "Data/historical-aliases.json|9232910|1D898AC39E6813EF32F76C673519DB1D3A94F127C0289BA96F5B9A43E3AB094B",
                "Data/history.zip|54279060|F4372CAE7C10B00A6D5C1E40237B094DCB0C849CCC815AFD085F42460D45F686",
                "Data/honors.zip|1181235|5D8610AF5CEDAD2D0E3A6BF0E16443E1A4D1AE177E0E950F16DC5C3EED5A1479",
                "Data/league-ranks.zip|5093022|7C9F06627406FCD0E721906F98E7CFD5FAD8A90C080AB43EA11C056601DA6B36",
                "Data/league-rates.json|112482|065D7B5B624A5A37251FF9F67A45A54C4D629A00DE3DB6BADCF389248CC7D639",
                "Data/league-titles.json|120239|B2B41FECC0F50D7800345AD50578ADD1810EB63785B9357DE27F9BAC9CC5F320",
                "Data/milestones.zip|7995893|91A102C7C52D6FA149ADE766D5CCA4D13C31FF2233EB5EB2F3453FCA0D6FD62B",
                "Data/nicknames.json|79415|4D16FC33CDDBA05A50D4FE654B830323A94B220B4CFB99525B1D3480B6BEC615",
                "Data/percentiles.zip|1047538|736DBDE8C8B2AE5404A039255AD5485198479AB208ECDC6A998E69B663D97B7E",
                "Data/player-games.zip|86363710|C8B70FFF5AE7B480E8C01225D52786C8A5B66E4AC3F8F7AACD990BBA803804D0",
                "Data/player-links.json|2960713|EBEFD18AE8FD774DA65C18B7A1075D2CD005456FFCFFA03E430BE452BB8A8E7D",
                "Data/postseason.zip|2753326|479291D30B388C05FFDE5156146E2CD1B8BB1A040E6FF7034E336D05F09CCB93",
                "Data/profiles.zip|10752195|642558FD30DB66C811C123F2CAC73690A4BB401E604F48333B1AA53AA17517EB",
                "Data/rank-summaries.zip|7890105|A4DC3E46F7BDC07840438490CA610D2D6D6AE88D408B868FD6B8E241E525CCA7",
                "Data/season-highlights.zip|5965623|E818490ABC053DCD03506E4214234DADBC69E23F882897D1BA062C85C2B4D489",
                "Data/season-stories.zip|11379809|823FE593D3820D97C0A5ACF0C39054970CC5ADAB232FA3D10C519AD9A1C33FE7",
                "Data/startup.zip|1290393|6A7AEEF43AB88796C016FE537897CDA9770B87AB95D2650BE34B79BEF3B89F1F",
                "Data/team-context.json|1140984|278EA7EC5868153850EAD590D57FA4FC4E998CF45905F671AAEBC727F28C7427",
                "Data/team-themes.json|3756|3548321809C693646919F8450204474F9511D4316089E0DDD6BD0A9BB7FD1735",
                "Data/teams.json|119170|11D3A3CF91BA8093DC23A73A57AE0CE22C36D6A7C51A2E0E921FC3F7091EA3A5",
                "Data/transactions.zip|10781377|1DA3E59E8CAC5C2F73305C9CD10EB3B9C599A0065C4C7F9BE2B6840C92ACD2F8",
                "Data/two-way-seasons.json|3083|DB7B99CEE7917EDF82C9D51918737136FF393545A0B29E4CE534575EAF3FEB9C",
                "Data/uniforms.json|2791929|DB3B57B127D232ED0273C0AF8B1C07864B459647E69BA7E497E2F70B40A0756B",
                "Data/war-hints.json|18807|10F4464B43FD0CC70A2A0B66CE4E4F7CE199E789BD2D433D99BCE337F65A765C",
                "Data/weighted-rates.json|32471|55B629D00FEF3A09B33AC78106F40F9E887C1577E21B55FD10E06899AF2FBD95",
                "Data/world-series.json|8276|78BD69B374CB9059AE681A5336CEEDD1AA2FEC9FC10E8023866DE6C6AC5E4AFA"
            };
            foreach (string entry in entries) {
                string[] pair = entry.Split('|');
                bool data = pair[0].StartsWith("Data/");
                string path = Path.Combine(root,pair[0]);
                try {
                    var file = new FileInfo(path);
                    if (!file.Exists) return "Windows cannot find or open " + pair[0] + ".";
                    if (file.Length != long.Parse(pair[1])) return "This file is incomplete or from another version: " + pair[0];
                    string stamp = Convert.ToBase64String(hash.ComputeHash(System.Text.Encoding.UTF8.GetBytes(file.FullName+"|"+entry+"|"+file.LastWriteTimeUtc.Ticks)));
                    if (data) {
                        stamps.Add(stamp);
                        if (Array.IndexOf(prior,stamp)>=0) continue;
                    }
                    if (progress!=null) progress(file.Name);
                    using (var stream = File.OpenRead(path)) {
                        if (BitConverter.ToString(hash.ComputeHash(stream)).Replace("-","") != pair[2])
                            return "This file differs from the original 2.10.12.6 copy: " + pair[0];
                    }
                } catch (IOException) { return "Windows could not read " + pair[0] + ". Close other copies and check the folder is available."; }
                  catch (UnauthorizedAccessException) { return "Windows denied access to " + pair[0] + ". Leave security settings on."; }
            }
        }
        if (String.Join(",",prior)!=String.Join(",",stamps.ToArray())) {
            try {
                Directory.CreateDirectory(Path.GetDirectoryName(cache));
                File.WriteAllLines(cache, stamps.ToArray());
            } catch (IOException) {} catch (UnauthorizedAccessException) {}
        }
        return null;
    }
    private static string Check(string root) {
        string baseDir = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        string cache = Path.Combine(baseDir,"APC Career Card","verified-2.10.12.6.txt");
        using (var dialog = new Form())
        using (var label = new Label())
        using (var worker = new System.ComponentModel.BackgroundWorker()) {
            dialog.Text=Title;
            dialog.StartPosition=FormStartPosition.CenterScreen;
            dialog.FormBorderStyle=FormBorderStyle.FixedDialog;
            dialog.ControlBox=false;
            dialog.AutoScaleMode=AutoScaleMode.Font;
            dialog.ClientSize=new System.Drawing.Size(410,95);
            label.Dock=DockStyle.Fill;
            label.TextAlign=System.Drawing.ContentAlignment.MiddleCenter;
            label.Text="Checking your installation...";
            dialog.Controls.Add(label);
            string issue="The installation check did not finish.";
            worker.WorkerReportsProgress=true;
            worker.DoWork+=(sender,e)=>{e.Result=Inspect(root,cache,name=>worker.ReportProgress(0,name));};
            worker.ProgressChanged+=(sender,e)=>{label.Text="Checking your installation...\\n"+e.UserState;};
            worker.RunWorkerCompleted+=(sender,e)=>{
                issue=e.Error==null ? (string)e.Result : "Windows could not finish checking the files.";
                dialog.Close();
            };
            dialog.Shown+=(sender,e)=>worker.RunWorkerAsync();
            dialog.ShowDialog();
            return issue;
        }
    }
    internal static string Arguments(string app) {
        return "-NoLogo -NoProfile -NonInteractive -STA -ExecutionPolicy Bypass -File \"" + Path.Combine(app, "Launch.ps1") + "\"";
    }
    [STAThread]
    private static int Main() {
        try {
            string root = AppDomain.CurrentDomain.BaseDirectory;
            string app = Path.Combine(root, "Application");
            long start123=DateTime.UtcNow.Ticks; string issue = Check(root); long check123=(DateTime.UtcNow.Ticks-start123)/10000;
            if (issue != null) return Problem(issue + "\n\n" + Extract);
            string exe = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
            if (!File.Exists(exe)) return Problem("Windows PowerShell is unavailable. See Getting Started.txt for help.");
            var info = new ProcessStartInfo(exe, Arguments(app)) {
                UseShellExecute=false, CreateNoWindow=true, WorkingDirectory=app
            };
            info.EnvironmentVariables["APCBStart123"]=start123.ToString(); info.EnvironmentVariables["APCBCheck123"]=check123.ToString(); using (var process = Process.Start(info)) {
                process.WaitForExit();
                if (process.ExitCode != 0)
                    return Problem("The helper closed unexpectedly. Open Application and run Check Installation.cmd. If Windows blocked the program, leave protection on and see Getting Started.txt.");
            }
            return 0;
        } catch (Exception ex) {
            return Problem("Windows could not start the helper. Keep protection on. See Getting Started.txt for help.\n\n" + ex.Message);
        }
    }
}
