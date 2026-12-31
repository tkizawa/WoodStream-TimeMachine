using System.Windows;
using Microsoft.Win32;

namespace WoodStreamTimeMachine.Services;

/// <summary>
/// Windows のアプリのテーマ設定（ライトモード / ダークモード）に応じて
/// アプリケーション全体の配色リソースを動的に切り替えるサービス
/// </summary>
public sealed class ThemeService : IDisposable
{
    private const string PersonalizeRegistryPath = @"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize";
    private const string AppsUseLightThemeValueName = "AppsUseLightTheme";
    private const string LightThemeUri = "Themes/LightTheme.xaml";
    private const string DarkThemeUri = "Themes/DarkTheme.xaml";

    private ResourceDictionary? _currentThemeDictionary;
    private bool _isSubscribed;
    private bool _disposed;

    /// <summary>
    /// 現在の Windows 設定に基づいてテーマを適用し、以降のテーマ変更を監視します。
    /// </summary>
    public void Start()
    {
        ApplyCurrentSystemTheme();

        if (!_isSubscribed)
        {
            SystemEvents.UserPreferenceChanged += OnUserPreferenceChanged;
            _isSubscribed = true;
        }
    }

    /// <summary>
    /// Windows のアプリモードがライトテーマかどうかを判定します。
    /// </summary>
    public static bool IsSystemLightTheme()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(PersonalizeRegistryPath);
            if (key?.GetValue(AppsUseLightThemeValueName) is int value)
            {
                return value != 0;
            }
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"テーマ設定の取得に失敗しました: {ex.Message}");
        }

        // 取得できない場合は既存の既定（ダーク）を維持
        return false;
    }

    /// <summary>
    /// 現在の Windows テーマ設定に合わせて ResourceDictionary を差し替えます。
    /// </summary>
    public void ApplyCurrentSystemTheme()
    {
        bool isLight = IsSystemLightTheme();
        var uri = new Uri(isLight ? LightThemeUri : DarkThemeUri, UriKind.Relative);
        var nextDictionary = new ResourceDictionary { Source = uri };

        var app = System.Windows.Application.Current;
        if (app == null) return;

        var merged = app.Resources.MergedDictionaries;
        if (_currentThemeDictionary != null)
        {
            merged.Remove(_currentThemeDictionary);
        }
        else
        {
            // App.xaml で読み込まれた既定テーマ辞書も差し替え対象に含める
            var existing = merged.FirstOrDefault(d =>
                d.Source != null &&
                (d.Source.OriginalString.EndsWith(LightThemeUri, StringComparison.OrdinalIgnoreCase) ||
                 d.Source.OriginalString.EndsWith(DarkThemeUri, StringComparison.OrdinalIgnoreCase)));
            if (existing != null)
            {
                merged.Remove(existing);
            }
        }

        merged.Add(nextDictionary);
        _currentThemeDictionary = nextDictionary;
    }

    private void OnUserPreferenceChanged(object sender, UserPreferenceChangedEventArgs e)
    {
        if (e.Category != UserPreferenceCategory.General) return;

        var app = System.Windows.Application.Current;
        if (app == null) return;

        app.Dispatcher.BeginInvoke(ApplyCurrentSystemTheme);
    }

    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;

        if (_isSubscribed)
        {
            SystemEvents.UserPreferenceChanged -= OnUserPreferenceChanged;
            _isSubscribed = false;
        }
    }
}
