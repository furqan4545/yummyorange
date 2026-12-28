using System;
using System.Collections.Generic;
using System.Threading;
using System.Windows.Threading;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>Watches the mouse and keyboard everywhere: while the left button is held and has moved (a drag), tapping
/// Shift, Ctrl or Alt asks for a wheel. Held modifiers are optional.
/// The hooks only look; they never swallow input. They live on their own thread with its own message loop, so a busy
/// UI thread can never make Windows drop them (it removes hooks that answer too slowly).</summary>
internal sealed class GestureMonitor : IDisposable
{
    const int DragThreshold = 6;

    readonly Dispatcher dispatcher;
    readonly Native.HookProc mouseProc,
        keyProc; // kept alive for as long as the hooks are
    IntPtr mouseHook,
        keyHook;
    Thread? hookThread;
    uint hookThreadId;
    bool buttonDown,
        dragging;
    Native.POINT downAt;
    readonly List<uint> held = [];
    public volatile bool HeldKeys;
    public volatile bool MouseOnly;

    /// <summary>A modifier was tapped during a drag. Raised on the UI thread with the cursor in physical pixels.</summary>
    public event Action<Wheel, Native.POINT>? WheelRequested;

    /// <summary>The drag ended (button released), wherever it was.</summary>
    public event Action? DragEnded;
    public event Action? EscapePressed;

    /// <summary>The left button went down somewhere (physical pixels).</summary>
    public event Action<Native.POINT>? ButtonDown;

    public bool IsDragging => dragging;

    public GestureMonitor(Dispatcher dispatcher)
    {
        this.dispatcher = dispatcher;
        mouseProc = OnMouse;
        keyProc = OnKey;
    }

    public bool Enabled
    {
        get => hookThread != null;
        set
        {
            if (value == Enabled)
                return;
            if (value)
                Start();
            else
                Stop();
        }
    }

    void Start()
    {
        var ready = new ManualResetEventSlim();
        hookThread = new Thread(() =>
        {
            hookThreadId = Native.GetCurrentThreadId();
            var module = Native.GetModuleHandle(null);
            mouseHook = Native.SetWindowsHookEx(Native.WH_MOUSE_LL, mouseProc, module, 0);
            keyHook = Native.SetWindowsHookEx(Native.WH_KEYBOARD_LL, keyProc, module, 0);
            ready.Set();
            while (Native.GetMessage(out _, IntPtr.Zero, 0, 0) > 0) { }
            if (mouseHook != IntPtr.Zero)
                Native.UnhookWindowsHookEx(mouseHook);
            if (keyHook != IntPtr.Zero)
                Native.UnhookWindowsHookEx(keyHook);
            mouseHook = keyHook = IntPtr.Zero;
        })
        {
            IsBackground = true,
            Name = "YummyOrange input hooks",
            Priority = ThreadPriority.AboveNormal,
        };
        hookThread.Start();
        ready.Wait(2000);
    }

    void Stop()
    {
        if (hookThread == null)
            return;
        Native.PostThreadMessage(hookThreadId, Native.WM_QUIT, IntPtr.Zero, IntPtr.Zero);
        hookThread.Join(1000);
        hookThread = null;
        buttonDown = dragging = false;
        held.Clear();
    }

    IntPtr OnMouse(int code, IntPtr wParam, IntPtr lParam)
    {
        if (code >= 0)
        {
            var msg = (int)wParam;
            var info = System.Runtime.InteropServices.Marshal.PtrToStructure<Native.MSLLHOOKSTRUCT>(
                lParam
            );
            switch (msg)
            {
                case Native.WM_LBUTTONDOWN:
                    buttonDown = true;
                    dragging = false;
                    downAt = info.pt;
                    var at = info.pt;
                    dispatcher.BeginInvoke(() => ButtonDown?.Invoke(at));
                    break;
                case Native.WM_MOUSEMOVE when buttonDown && !dragging:
                    if (
                        Math.Abs(info.pt.X - downAt.X) > DragThreshold
                        || Math.Abs(info.pt.Y - downAt.Y) > DragThreshold
                    )
                    {
                        dragging = true;
                        if (HeldKeys && held.Count != 0 && WheelFor(held[^1]) is Wheel w)
                        {
                            var cursor = info.pt;
                            dispatcher.BeginInvoke(() => WheelRequested?.Invoke(w, cursor));
                        }
                        else if (MouseOnly)
                        {
                            var cursor = info.pt;
                            dispatcher.BeginInvoke(() => WheelRequested?.Invoke(Wheel.Convert, cursor));
                        }
                    }
                    break;
                case Native.WM_LBUTTONUP:
                    var wasDragging = dragging;
                    buttonDown = false;
                    dragging = false;
                    if (wasDragging)
                        dispatcher.BeginInvoke(() => DragEnded?.Invoke());
                    break;
            }
        }
        return Native.CallNextHookEx(mouseHook, code, wParam, lParam);
    }

    IntPtr OnKey(int code, IntPtr wParam, IntPtr lParam)
    {
        if (code >= 0)
        {
            var msg = (int)wParam;
            var info =
                System.Runtime.InteropServices.Marshal.PtrToStructure<Native.KBDLLHOOKSTRUCT>(
                    lParam
                );
            var down = msg is Native.WM_KEYDOWN or Native.WM_SYSKEYDOWN;
            var up = msg is Native.WM_KEYUP or Native.WM_SYSKEYUP;
            if (info.vkCode == Native.VK_ESCAPE && down)
                dispatcher.BeginInvoke(() => EscapePressed?.Invoke());
            if (WheelFor(info.vkCode) is Wheel w)
            {
                if (down && !held.Contains(info.vkCode))
                {
                    held.Add(info.vkCode);
                    if (dragging)
                    {
                        var cursor = Native.Cursor();
                        dispatcher.BeginInvoke(() => WheelRequested?.Invoke(w, cursor));
                    }
                }
                else if (up) held.Remove(info.vkCode);
            }
        }
        return Native.CallNextHookEx(keyHook, code, wParam, lParam);
    }

    public static Wheel? WheelFor(uint vk) =>
        vk switch
        {
            Native.VK_LSHIFT or Native.VK_RSHIFT or 0x10 => Wheel.Convert,
            Native.VK_LCONTROL or Native.VK_RCONTROL or 0x11 => Wheel.Tools,
            Native.VK_LMENU or Native.VK_RMENU or 0x12 => Wheel.Actions,
            _ => null,
        };

    public void Dispose() => Stop();
}
