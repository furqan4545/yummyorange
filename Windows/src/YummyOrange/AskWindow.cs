using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using YummyOrange.Core;

namespace YummyOrange;

/// <summary>A small form for a tool's questions (Trim's start and end, Resize's size…). Enter runs it, Esc cancels.</summary>
internal sealed class AskWindow : Window
{
    readonly Dictionary<string, Control> inputs = [];
    bool ok;

    AskWindow(Command command, IReadOnlyList<OptionField> fields, IReadOnlyList<string> items)
    {
        var title = command.PlainTitle;
        Title = title;
        SizeToContent = SizeToContent.WidthAndHeight;
        ResizeMode = ResizeMode.NoResize;
        WindowStartupLocation = WindowStartupLocation.CenterScreen;
        Topmost = true;
        ShowInTaskbar = true;
        Background = Theme.Panel;
        try
        {
            Icon = System.Windows.Media.Imaging.BitmapFrame.Create(
                new System.Uri("pack://application:,,,/Assets/icon-256.png")
            );
        }
        catch { }

        var root = new StackPanel { Margin = new Thickness(20), MinWidth = 320 };
        root.Children.Add(
            new TextBlock
            {
                Text = items.Count == 1 ? JobRunner.DisplayName(items[0]) : $"{items.Count} items",
                Foreground = Theme.SubText,
                Margin = new Thickness(0, 0, 0, 12),
                TextTrimming = TextTrimming.CharacterEllipsis,
                MaxWidth = 360,
            }
        );
        var grid = new Grid();
        grid.ColumnDefinitions.Add(new ColumnDefinition { Width = GridLength.Auto });
        grid.ColumnDefinitions.Add(
            new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) }
        );
        var row = 0;
        Control? first = null;
        foreach (var f in fields)
        {
            grid.RowDefinitions.Add(new RowDefinition());
            var label = new TextBlock
            {
                Text = f.Label,
                Foreground = Theme.Text,
                VerticalAlignment = VerticalAlignment.Center,
                Margin = new Thickness(0, 4, 12, 4),
            };
            Grid.SetRow(label, row);
            grid.Children.Add(label);
            Control input;
            if (f.Kind == FieldKind.Choice && f.Choices is { Length: > 0 })
            {
                var box = new ComboBox
                {
                    ItemsSource = f.Choices,
                    SelectedItem = f.Choices.Contains(f.Default) ? f.Default : f.Choices[0],
                    MinWidth = 200,
                    Margin = new Thickness(0, 4, 0, 4),
                };
                input = box;
            }
            else if (f.Kind == FieldKind.Password)
                input = new PasswordBox { MinWidth = 200, Margin = new Thickness(0, 4, 0, 4), Padding = new Thickness(4) };
            else
            {
                var box = new TextBox
                {
                    Text = f.Default,
                    MinWidth = 200,
                    Margin = new Thickness(0, 4, 0, 4),
                    Padding = new Thickness(4, 3, 4, 3),
                };
                box.MaxWidth = 415;
                box.GotKeyboardFocus += (_, _) => box.SelectAll();
                input = box;
            }
            first ??= input;
            Grid.SetRow(input, row);
            Grid.SetColumn(input, 1);
            grid.Children.Add(input);
            inputs[f.Key] = input;
            row++;
            if (!string.IsNullOrEmpty(f.Hint))
            {
                grid.RowDefinitions.Add(new RowDefinition());
                var hint = new TextBlock
                {
                    Text = f.Hint,
                    Foreground = Theme.SubText,
                    FontSize = 11,
                    Margin = new Thickness(0, 0, 0, 6),
                };
                Grid.SetRow(hint, row);
                Grid.SetColumn(hint, 1);
                grid.Children.Add(hint);
                row++;
            }
        }
        if (command.Id is "trim" or "snapshot" or "bleep" or "split")
            root.Children.Add(new MediaStrip(command.Id, items[0], inputs));
        if (command.Id == "organize" && items.Count == 1)
            root.Children.Add(new PageStrip(items[0], (TextBox)inputs["order"]));
        root.Children.Add(grid);

        var buttons = new StackPanel
        {
            Orientation = Orientation.Horizontal,
            HorizontalAlignment = HorizontalAlignment.Right,
            Margin = new Thickness(0, 16, 0, 0),
        };
        var cancel = new Button
        {
            Content = "Cancel",
            IsCancel = true,
            MinWidth = 80,
            Padding = new Thickness(10, 4, 10, 4),
            Margin = new Thickness(0, 0, 8, 0),
        };
        var go = new Button
        {
            Content = title.Replace("…", ""),
            IsDefault = true,
            MinWidth = 80,
            Padding = new Thickness(10, 4, 10, 4),
        };
        go.Click += (_, _) =>
        {
            ok = true;
            Close();
        };
        buttons.Children.Add(cancel);
        buttons.Children.Add(go);
        root.Children.Add(buttons);
        Content = root;
        Loaded += (_, _) =>
        {
            Activate();
            first?.Focus();
            if (first != null)
                Keyboard.Focus(first);
        };
    }

    /// <summary>Asks, and returns the answers (null when cancelled).</summary>
    public static ToolOptions? Ask(
        Command command,
        IReadOnlyList<OptionField> fields,
        IReadOnlyList<string> items
    )
    {
        var w = new AskWindow(command, fields, items);
        w.ShowDialog();
        if (!w.ok)
            return null;
        var o = new ToolOptions();
        foreach (var (key, control) in w.inputs)
            o[key] = control switch
            {
                ComboBox c => c.SelectedItem?.ToString() ?? "",
                TextBox t => t.Text,
                PasswordBox p => p.Password,
                _ => "",
            };
        return o;
    }
}
