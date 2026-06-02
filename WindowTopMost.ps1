# ============================================================
#  窗口置顶工具 - Always On Top Utility
#  用法：右键此文件 → "使用 PowerShell 运行"
#  或在 PowerShell 中执行：powershell -File WindowTopMost.ps1
# ============================================================

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# Win32 API 声明
Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Collections.Generic;
using System.Diagnostics;

public class Win32Helper {
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll")]
    public static extern int GetWindowTextLength(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);

    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern IntPtr GetWindowLongPtr(IntPtr hWnd, int nIndex);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);

    public static readonly IntPtr HWND_TOPMOST = new IntPtr(-1);
    public static readonly IntPtr HWND_NOTOPMOST = new IntPtr(-2);
    public const uint SWP_NOSIZE = 0x0001;
    public const uint SWP_NOMOVE = 0x0002;
    public const uint SWP_NOACTIVATE = 0x0010;
    public const int GWL_EXSTYLE = -20;
    public const int WS_EX_TOPMOST = 0x00000008;
    public const int SW_RESTORE = 9;

    public class WindowInfo {
        public IntPtr Handle;
        public string Title;
        public string ProcessName;
        public uint ProcessId;
        public bool IsTopMost;
    }

    public static List<WindowInfo> GetAllWindows() {
        var windows = new List<WindowInfo>();
        EnumWindows((hWnd, lParam) => {
            if (IsWindowVisible(hWnd)) {
                int len = GetWindowTextLength(hWnd);
                if (len > 0) {
                    var sb = new StringBuilder(len + 1);
                    GetWindowText(hWnd, sb, len + 1);
                    string title = sb.ToString().Trim();
                    if (!string.IsNullOrEmpty(title)) {
                        uint pid;
                        GetWindowThreadProcessId(hWnd, out pid);
                        string procName = "";
                        try {
                            var proc = Process.GetProcessById((int)pid);
                            procName = proc.ProcessName;
                        } catch {}

                        int exStyle = (int)GetWindowLongPtr(hWnd, GWL_EXSTYLE);
                        bool topMost = (exStyle & WS_EX_TOPMOST) != 0;

                        windows.Add(new WindowInfo {
                            Handle = hWnd,
                            Title = title,
                            ProcessName = procName,
                            ProcessId = pid,
                            IsTopMost = topMost
                        });
                    }
                }
            }
            return true;
        }, IntPtr.Zero);
        return windows;
    }

    public static void SetTopMost(IntPtr hWnd) {
        SetWindowPos(hWnd, HWND_TOPMOST, 0, 0, 0, 0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    }

    public static void RemoveTopMost(IntPtr hWnd) {
        SetWindowPos(hWnd, HWND_NOTOPMOST, 0, 0, 0, 0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    }

    public static void ActivateWindow(IntPtr hWnd) {
        if (IsIconic(hWnd))
            ShowWindow(hWnd, SW_RESTORE);
        SetForegroundWindow(hWnd);
    }
}
"@

# ─── XAML UI ────────────────────────────────────────────────────────
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="窗口置顶工具" Height="560" Width="620"
        WindowStartupLocation="CenterScreen" ResizeMode="CanResizeWithGrip"
        Background="#1E1E2E" Foreground="#CDD6F4"
        FontFamily="Microsoft YaHei UI">
    <Window.Resources>
        <Style x:Key="BtnStyle" TargetType="Button">
            <Setter Property="Background" Value="#45475A"/>
            <Setter Property="Foreground" Value="#CDD6F4"/>
            <Setter Property="BorderBrush" Value="#585B70"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="14,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#585B70"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter Property="Background" Value="#6C7086"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="PinBtnStyle" TargetType="Button" BasedOn="{StaticResource BtnStyle}">
            <Setter Property="Background" Value="#89B4FA"/>
            <Setter Property="Foreground" Value="#1E1E2E"/>
            <Setter Property="FontWeight" Value="Bold"/>
        </Style>
        <Style x:Key="UnpinBtnStyle" TargetType="Button" BasedOn="{StaticResource BtnStyle}">
            <Setter Property="Background" Value="#F38BA8"/>
            <Setter Property="Foreground" Value="#1E1E2E"/>
            <Setter Property="FontWeight" Value="Bold"/>
        </Style>
    </Window.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- 标题 -->
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="📌 窗口置顶工具" FontSize="22" FontWeight="Bold" Foreground="#89B4FA"/>
            <TextBlock Text="选择窗口 → 点击「置顶」，窗口将始终保持在最前面" FontSize="12" Foreground="#A6ADC8" Margin="0,4,0,0"/>
        </StackPanel>

        <!-- 搜索栏 + 按钮 -->
        <DockPanel Grid.Row="1" Margin="0,0,0,10">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="8,0,0,0">
                <Button x:Name="btnRefresh" Content="🔄 刷新" Style="{StaticResource BtnStyle}" Margin="4,0"/>
            </StackPanel>
            <Border Background="#313244" CornerRadius="6" BorderBrush="#45475A" BorderThickness="1">
                <TextBox x:Name="txtSearch" Background="Transparent" Foreground="#CDD6F4"
                         BorderThickness="0" Padding="10,8" FontSize="13"
                         VerticalContentAlignment="Center"/>
            </Border>
        </DockPanel>

        <!-- 窗口列表 -->
        <Border Grid.Row="2" Background="#313244" CornerRadius="8" BorderBrush="#45475A" BorderThickness="1">
            <ListView x:Name="lvWindows" Background="Transparent" BorderThickness="0"
                      Foreground="#CDD6F4" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
                <ListView.View>
                    <GridView>
                        <GridViewColumn Header="状态" Width="46">
                            <GridViewColumn.CellTemplate>
                                <DataTemplate>
                                    <TextBlock Text="{Binding StatusIcon}" FontSize="16" HorizontalAlignment="Center"/>
                                </DataTemplate>
                            </GridViewColumn.CellTemplate>
                        </GridViewColumn>
                        <GridViewColumn Header="窗口标题" Width="260">
                            <GridViewColumn.CellTemplate>
                                <DataTemplate>
                                    <TextBlock Text="{Binding Title}" Foreground="#CDD6F4"
                                               TextTrimming="CharacterEllipsis" ToolTip="{Binding Title}"/>
                                </DataTemplate>
                            </GridViewColumn.CellTemplate>
                        </GridViewColumn>
                        <GridViewColumn Header="进程" Width="120">
                            <GridViewColumn.CellTemplate>
                                <DataTemplate>
                                    <TextBlock Text="{Binding ProcessName}" Foreground="#A6ADC8"
                                               TextTrimming="CharacterEllipsis"/>
                                </DataTemplate>
                            </GridViewColumn.CellTemplate>
                        </GridViewColumn>
                        <GridViewColumn Header="操作" Width="145">
                            <GridViewColumn.CellTemplate>
                                <DataTemplate>
                                    <StackPanel Orientation="Horizontal">
                                        <Button x:Name="btnPin" Content="📌 置顶" Tag="{Binding}"
                                                Style="{StaticResource PinBtnStyle}" Margin="0,0,4,0"
                                                Padding="8,4" FontSize="12"/>
                                        <Button x:Name="btnUnpin" Content="✖ 取消" Tag="{Binding}"
                                                Style="{StaticResource UnpinBtnStyle}" Margin="0,0,4,0"
                                                Padding="8,4" FontSize="12"/>
                                        <Button x:Name="btnFocus" Content="🔍" Tag="{Binding}"
                                                Style="{StaticResource BtnStyle}"
                                                Padding="8,4" FontSize="12" ToolTip="跳转到该窗口"/>
                                    </StackPanel>
                                </DataTemplate>
                            </GridViewColumn.CellTemplate>
                        </GridViewColumn>
                    </GridView>
                </ListView.View>
            </ListView>
        </Border>

        <!-- 底部状态栏 -->
        <DockPanel Grid.Row="3" Margin="0,10,0,0">
            <TextBlock x:Name="txtStatus" DockPanel.Dock="Left" Foreground="#A6ADC8" FontSize="12"
                       VerticalAlignment="Center" Text="就绪"/>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" HorizontalAlignment="Right">
                <TextBlock x:Name="txtPinnedCount" Foreground="#89B4FA" FontSize="12"
                           VerticalAlignment="Center"/>
            </StackPanel>
        </DockPanel>
    </Grid>
</Window>
"@

# ─── 加载 XAML ──────────────────────────────────────────────────────
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# 控件引用
$lvWindows   = $window.FindName("lvWindows")
$txtSearch   = $window.FindName("txtSearch")
$txtStatus   = $window.FindName("txtStatus")
$txtPinnedCount = $window.FindName("txtPinnedCount")
$btnRefresh  = $window.FindName("btnRefresh")

# 存储已置顶窗口句柄
$script:pinnedHandles = @{}
$script:allWindows = @()

# ─── 刷新窗口列表 ──────────────────────────────────────────────────
function Refresh-WindowList {
    param([string]$filter = "")

    $script:allWindows = [Win32Helper]::GetAllWindows()

    # 更新已知的置顶状态
    foreach ($w in $script:allWindows) {
        $hwnd = $w.Handle.ToInt64()
        if ($script:pinnedHandles.ContainsKey($hwnd)) {
            $w.IsTopMost = $true
        }
    }

    $displayList = New-Object System.Collections.ObjectModel.ObservableCollection[PSObject]

    foreach ($w in $script:allWindows) {
        $title = $w.Title
        if ($filter -and $title -notlike "*$filter*" -and $w.ProcessName -notlike "*$filter*") {
            continue
        }
        $icon = if ($w.IsTopMost) { "📌" } else { "  " }
        [void]$displayList.Add([PSCustomObject]@{
            StatusIcon  = $icon
            Title       = $title
            ProcessName = $w.ProcessName
            Handle      = $w.Handle
            IsTopMost   = $w.IsTopMost
        })
    }

    $lvWindows.ItemsSource = $displayList
    $pinnedCount = $script:pinnedHandles.Count
    $txtStatus.Text = "共 $($displayList.Count) 个窗口"
    $txtPinnedCount.Text = if ($pinnedCount -gt 0) { "已置顶: $pinnedCount 个" } else { "" }
}

# ─── 事件绑定 ────────────────────────────────────────────────────────

# 刷新按钮
$btnRefresh.Add_Click({
    Refresh-WindowList -filter $txtSearch.Text
})

# 搜索框实时过滤
$txtSearch.Add_TextChanged({
    Refresh-WindowList -filter $txtSearch.Text
})

# 列表内按钮点击 (事件冒泡)
$lvWindows.AddHandler([System.Windows.Controls.Button]::ClickEvent, [System.Windows.RoutedEventHandler]{
    param($sender, $e)

    $btn = $e.OriginalSource
    if ($btn -isnot [System.Windows.Controls.Button]) { return }

    $item = $btn.Tag
    if (-not $item -or -not $item.Handle) { return }

    $hwnd = $item.Handle
    $key = $hwnd.ToInt64()

    switch ($btn.Name) {
        "btnPin" {
            [Win32Helper]::SetTopMost($hwnd)
            $script:pinnedHandles[$key] = $item.Title
            $txtStatus.Text = "✅ 已置顶: $($item.Title)"
            Refresh-WindowList -filter $txtSearch.Text
        }
        "btnUnpin" {
            [Win32Helper]::RemoveTopMost($hwnd)
            $script:pinnedHandles.Remove($key)
            $txtStatus.Text = "❎ 已取消置顶: $($item.Title)"
            Refresh-WindowList -filter $txtSearch.Text
        }
        "btnFocus" {
            [Win32Helper]::ActivateWindow($hwnd)
        }
    }
})

# 窗口加载时刷新
$window.Add_Loaded({
    Refresh-WindowList
})

# 右键菜单：置顶/取消置顶
$contextMenu = New-Object System.Windows.Controls.ContextMenu

$miPin = New-Object System.Windows.Controls.MenuItem
$miPin.Header = "📌 置顶此窗口"
$miPin.Add_Click({
    $sel = $lvWindows.SelectedItem
    if ($sel) {
        [Win32Helper]::SetTopMost($sel.Handle)
        $script:pinnedHandles[$sel.Handle.ToInt64()] = $sel.Title
        Refresh-WindowList -filter $txtSearch.Text
    }
})

$miUnpin = New-Object System.Windows.Controls.MenuItem
$miUnpin.Header = "✖ 取消置顶"
$miUnpin.Add_Click({
    $sel = $lvWindows.SelectedItem
    if ($sel) {
        [Win32Helper]::RemoveTopMost($sel.Handle)
        $script:pinnedHandles.Remove($sel.Handle.ToInt64())
        Refresh-WindowList -filter $txtSearch.Text
    }
})

$miFocus = New-Object System.Windows.Controls.MenuItem
$miFocus.Header = "🔍 跳转到窗口"
$miFocus.Add_Click({
    $sel = $lvWindows.SelectedItem
    if ($sel) {
        [Win32Helper]::ActivateWindow($sel.Handle)
    }
})

[void]$contextMenu.Items.Add($miPin)
[void]$contextMenu.Items.Add($miUnpin)
[void]$contextMenu.Items.Add([System.Windows.Controls.Separator]::new())
[void]$contextMenu.Items.Add($miFocus)

$lvWindows.ContextMenu = $contextMenu

# 快捷键提示
$txtSearch.ToolTip = "输入关键字搜索窗口（按标题或进程名过滤）"

# ─── 显示窗口 ────────────────────────────────────────────────────────
# 确保关闭时清理
$window.Add_Closed({
    $script:pinnedHandles.Clear()
})

$window.ShowDialog()
