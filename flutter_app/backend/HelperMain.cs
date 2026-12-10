using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;
using Cmm;

public static class HelperMain
{
    private const string HelperVersion = "1.1.0";

    [STAThread]
    public static int Main(string[] args)
    {
        string output = null;
        var response = new Dictionary<string, object>();
        response["ok"] = false;
        response["version"] = HelperVersion;
        try
        {
            string command = args.Length > 0 ? args[0].ToLowerInvariant() : "scan";
            var opts = ParseOptions(args);
            if (!opts.TryGetValue("output", out output) || string.IsNullOrEmpty(output))
                output = Path.Combine(Path.GetTempPath(), "cmm_helper_response.json");

            response["elevated"] = Native.IsElevated();
            response["classicMenu"] = Manager.IsClassicMenuActive();

            switch (command)
            {
                case "scan":
                case "refresh":
                {
                    var scan = Scanner.ScanAll(false, null);
                    AddScan(response, scan);
                    response["ok"] = true;
                    break;
                }
                case "status":
                {
                    AddState(response);
                    response["ok"] = true;
                    break;
                }
                case "file-types":
                {
                    response["fileTypes"] = BuildFileTypes();
                    AddState(response);
                    response["ok"] = true;
                    break;
                }
                case "file-type":
                {
                    string key = Get(opts, "key", "*");
                    var all = Scanner.ScanAll(false, null);
                    var entries = Scanner.ScanFileType(key, all.Entries, all.Warnings, false);
                    response["entries"] = entries.Select(SerializeEntry).ToList();
                    response["fileTypes"] = BuildFileTypes();
                    AddState(response);
                    response["ok"] = true;
                    break;
                }
                case "toggle":
                {
                    string id = Get(opts, "id", null);
                    bool enable = GetBool(opts, "enable");
                    if (string.IsNullOrEmpty(id)) throw new InvalidOperationException("missing --id");
                    var scan = Scanner.ScanAll(false, null);
                    MenuEntry entry = scan.Entries.FirstOrDefault(delegate(MenuEntry e) { return string.Equals(e.Id, id, StringComparison.OrdinalIgnoreCase); });
                    if (entry == null && id.StartsWith("filetype:", StringComparison.OrdinalIgnoreCase))
                    {
                        string[] parts = id.Split(new char[] { ':' }, 3);
                        if (parts.Length >= 2)
                        {
                            var fileEntries = Scanner.ScanFileType(parts[1], scan.Entries, scan.Warnings, false);
                            entry = fileEntries.FirstOrDefault(delegate(MenuEntry e) { return string.Equals(e.Id, id, StringComparison.OrdinalIgnoreCase); });
                        }
                    }
                    if (entry == null) throw new InvalidOperationException("menu entry not found: " + id);
                    OperationResult result = Manager.Toggle(entry, enable);
                    if (!result.Success)
                    {
                        response["message"] = result.Message;
                        response["ok"] = false;
                        break;
                    }
                    response["message"] = result.Message;
                    var refreshed = Scanner.ScanAll(false, null);
                    AddScan(response, refreshed);
                    response["ok"] = true;
                    break;
                }
                case "undo":
                {
                    OperationResult result = Manager.UndoLast();
                    response["message"] = result.Message;
                    if (!result.Success)
                    {
                        response["ok"] = false;
                        break;
                    }
                    AddScan(response, Scanner.ScanAll(false, null));
                    response["ok"] = true;
                    break;
                }
                case "restore":
                {
                    OperationResult result = Manager.RestoreAll();
                    response["message"] = result.Message;
                    if (!result.Success)
                    {
                        response["ok"] = false;
                        break;
                    }
                    AddScan(response, Scanner.ScanAll(false, null));
                    response["ok"] = true;
                    break;
                }
                case "set-menu-style":
                {
                    bool classic = GetBool(opts, "classic");
                    OperationResult result = Manager.SetClassicMenu(classic);
                    response["message"] = result.Message;
                    if (!result.Success)
                    {
                        response["ok"] = false;
                        break;
                    }
                    AddScan(response, Scanner.ScanAll(false, null));
                    response["ok"] = true;
                    break;
                }
                case "add-custom":
                {
                    string scope = Get(opts, "scope", ScopeKeys.AllFiles);
                    string label = Get(opts, "label", null);
                    string commandText = Get(opts, "command", null);
                    string icon = Get(opts, "icon", "");
                    bool extended = GetBool(opts, "extended");
                    OperationResult result = Manager.CreateCustom(scope, label, commandText, icon, extended);
                    response["message"] = result.Message;
                    if (!result.Success)
                    {
                        response["ok"] = false;
                        break;
                    }
                    AddScan(response, Scanner.ScanAll(false, null));
                    response["ok"] = true;
                    break;
                }
                case "delete-custom":
                {
                    string id = Get(opts, "id", null);
                    if (string.IsNullOrEmpty(id)) throw new InvalidOperationException("missing --id");
                    var scan = Scanner.ScanAll(false, null);
                    MenuEntry entry = scan.Entries.FirstOrDefault(delegate(MenuEntry e) { return string.Equals(e.Id, id, StringComparison.OrdinalIgnoreCase); });
                    if (entry == null) throw new InvalidOperationException("custom entry not found: " + id);
                    OperationResult result = Manager.DeleteCustom(entry);
                    response["message"] = result.Message;
                    if (!result.Success)
                    {
                        response["ok"] = false;
                        break;
                    }
                    AddScan(response, Scanner.ScanAll(false, null));
                    response["ok"] = true;
                    break;
                }
                case "restart-explorer":
                {
                    Manager.RestartExplorer();
                    System.Threading.Thread.Sleep(800);
                    if (Process.GetProcessesByName("explorer").Length == 0)
                        throw new InvalidOperationException("Explorer did not restart");
                    response["message"] = "Explorer restarted";
                    response["ok"] = true;
                    break;
                }
                case "open-data-folder":
                {
                    Directory.CreateDirectory(AppPaths.DataDir);
                    var psi = new ProcessStartInfo("explorer.exe", "\"" + AppPaths.DataDir + "\"");
                    psi.UseShellExecute = false;
                    Process.Start(psi);
                    response["message"] = "Opened data directory";
                    response["ok"] = true;
                    break;
                }
                default:
                    throw new InvalidOperationException("unknown command: " + command);
            }
        }
        catch (Exception ex)
        {
            response["ok"] = false;
            response["message"] = ex.GetType().Name + ": " + ex.Message;
            response["error"] = ex.ToString();
        }

        try
        {
            var serializer = new JavaScriptSerializer();
            serializer.MaxJsonLength = 8 * 1024 * 1024;
            File.WriteAllText(output, serializer.Serialize(response), new UTF8Encoding(false));
        }
        catch
        {
            return 2;
        }
        return Convert.ToBoolean(response["ok"]) ? 0 : 1;
    }

    private static void AddScan(Dictionary<string, object> response, ScanResult scan)
    {
        response["entries"] = scan.Entries.Select(SerializeEntry).ToList();
        response["warnings"] = scan.Warnings.ToList();
        response["elapsedMs"] = scan.ElapsedMilliseconds;
        response["fileTypes"] = BuildFileTypes();
        AddState(response);
    }

    private static void AddState(Dictionary<string, object> response)
    {
        response["activeChanges"] = Manager.ActiveChangeCount;
        response["classicMenu"] = Manager.IsClassicMenuActive();
        response["elevated"] = Native.IsElevated();
        response["history"] = Manager.GetHistory(20).Select(delegate(ChangeGroup g)
        {
            var h = new Dictionary<string, object>();
            h["description"] = g.Description;
            h["time"] = g.TimeText;
            h["status"] = g.StatusText;
            h["undone"] = g.Undone;
            return h;
        }).ToList();
        response["dataDir"] = AppPaths.DataDir;
    }

    private static List<Dictionary<string, object>> BuildFileTypes()
    {
        return Scanner.BuildFileTypeOptions().Select(delegate(FileTypeOption f)
        {
            var d = new Dictionary<string, object>();
            d["key"] = f.Key;
            d["display"] = f.Display;
            d["description"] = f.Description;
            return d;
        }).ToList();
    }

    private static Dictionary<string, object> SerializeEntry(MenuEntry e)
    {
        var d = new Dictionary<string, object>();
        d["id"] = e.Id;
        d["title"] = e.Title;
        d["subtitle"] = e.Subtitle;
        d["description"] = e.Description;
        d["kind"] = e.PrimaryKind.ToString();
        d["kinds"] = e.Kinds.Select(delegate(EntryKind k) { return k.ToString(); }).ToList();
        d["badge"] = e.Badge;
        d["enabled"] = e.IsEnabled;
        d["requiresAdmin"] = e.RequiresAdmin;
        d["isSystem"] = e.IsSystem;
        d["isOrphan"] = e.IsOrphan;
        d["isCustom"] = e.IsCustom;
        d["isAvailable"] = e.IsAvailable;
        d["scopeText"] = e.ScopeText;
        d["technicalPath"] = e.TechnicalPath;
        d["command"] = e.Command;
        d["clsid"] = e.Clsid;
        d["packageDisplay"] = e.PackageDisplay;
        d["handlerPath"] = e.HandlerPath;
        d["disabledReason"] = e.DisabledReason;
        d["isExternalDisabled"] = e.IsExternalDisabled;
        d["vendorText"] = e.VendorText;
        d["actionHint"] = e.ActionHint;
        d["iconLetter"] = e.IconLetter;
        d["types"] = e.Types.ToList();
        d["details"] = e.DetailRows.Select(delegate(KeyValuePair<string, string> p)
        {
            var row = new Dictionary<string, object>();
            row["label"] = p.Key;
            row["value"] = p.Value;
            return row;
        }).ToList();
        return d;
    }

    private static Dictionary<string, string> ParseOptions(string[] args)
    {
        var opts = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        for (int i = 1; i < args.Length; i++)
        {
            string token = args[i];
            if (!token.StartsWith("--", StringComparison.Ordinal)) continue;
            string key = token.Substring(2);
            string value = "true";
            if (i + 1 < args.Length && !args[i + 1].StartsWith("--", StringComparison.Ordinal))
            {
                value = args[i + 1];
                i++;
            }
            opts[key] = value;
        }
        return opts;
    }

    private static string Get(Dictionary<string, string> opts, string key, string fallback)
    {
        string value;
        return opts.TryGetValue(key, out value) ? value : fallback;
    }

    private static bool GetBool(Dictionary<string, string> opts, string key)
    {
        string value;
        if (!opts.TryGetValue(key, out value)) return false;
        return string.Equals(value, "true", StringComparison.OrdinalIgnoreCase)
            || string.Equals(value, "1", StringComparison.OrdinalIgnoreCase)
            || string.Equals(value, "yes", StringComparison.OrdinalIgnoreCase);
    }
}
