using System;
using System.Windows.Interop;

namespace YummyOrange;

/// <summary>One system-wide shortcut (Win+Alt+V), received by a hidden message-only window on the UI thread.</summary>
internal sealed class Hotkey : IDisposable
{
    public const string Label = "Win+Alt+V";
    const int Id = 0x594F; // "YO"
    const uint VK_V = 0x56;

    readonly HwndSource window;
    bool registered;

    public event Action? Pressed;

    public Hotkey()
    {
        // HWND_MESSAGE (-3): a window that only receives messages; never shown, never in Alt+Tab.
        window = new HwndSource(
            new HwndSourceParameters("YummyOrangeHotkey")
            {
                ParentWindow = new IntPtr(-3),
                WindowStyle = 0,
            }
        );
        window.AddHook(
            (IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled) =>
            {
                if (msg == Native.WM_HOTKEY && wParam.ToInt32() == Id)
                {
                    handled = true;
                    Pressed?.Invoke();
                }
                return IntPtr.Zero;
            }
        );
    }

    /// <summary>Turns the shortcut on or off. False when another app already owns Win+Alt+V.</summary>
    public bool SetEnabled(bool on)
    {
        if (on == registered)
            return true;
        if (on)
            registered = Native.RegisterHotKey(
                window.Handle,
                Id,
                Native.MOD_WIN | Native.MOD_ALT | Native.MOD_NOREPEAT,
                VK_V
            );
        else
        {
            Native.UnregisterHotKey(window.Handle, Id);
            registered = false;
        }
        return registered == on;
    }

    public bool IsOn => registered;

    public void Dispose()
    {
        SetEnabled(false);
        window.Dispose();
    }
}
