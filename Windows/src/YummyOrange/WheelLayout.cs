using System;
using System.Windows;
using System.Windows.Media;
using static System.Math;

namespace YummyOrange;

// Same coordinate system and spring as Sources/DropWheel/WheelGeometry.swift, flipped for WPF.
internal sealed class WheelLayout
{
    internal const double Hole = 42.24;
    internal readonly record struct Petal(double Angle, double Sector, double Inner, double Outer)
    {
        public Point Anchor => Polar(Inner < 100 ? 84.5312 : 157.52, Angle);
        internal static Point Polar(double r, double a) => new(r * Cos(a), -r * Sin(a));

        public StreamGeometry Path(double bloom = 1)
        {
            double start = Angle - Sector / 2, end = Angle + Sector / 2;
            double ri = Inner * bloom, ro = 50.4 + (Outer - 50.4) * bloom, gap = 2.5 * bloom;
            double Half(double r) => Asin(Min(gap / Max(gap + .01, r), .95));
            double iS = start + Half(ri), iE = end - Half(ri), ac = Min((iE - iS) * .18, .18);
            double rC = ri / Max(Cos(ac), .01), rA = ri * Tan(ac) + rC, rB = ro - 20.16 * bloom;
            double oS = start + Half(ro), oE = end - Half(ro), oc = Min((oE - oS) * .24, .15);
            var geo = new StreamGeometry();
            using (var c = geo.Open())
            {
                c.BeginFigure(Polar(rA, start + Half(rA)), true, true);
                c.LineTo(Polar(rB, start + Half(rB)), true, false);
                c.QuadraticBezierTo(Polar(ro, oS), Polar(ro, oS + oc), true, false);
                c.ArcTo(Polar(ro, oE - oc), new Size(ro, ro), 0, oE - oS - oc * 2 > PI, SweepDirection.Counterclockwise, true, false);
                c.QuadraticBezierTo(Polar(ro, oE), Polar(rB, end - Half(rB)), true, false);
                c.LineTo(Polar(rA, end - Half(rA)), true, false);
                c.QuadraticBezierTo(Polar(rC, end - Half(rC)), Polar(ri, iE - ac), true, false);
                c.ArcTo(Polar(ri, iS + ac), new Size(ri, ri), 0, iE - iS - 2 * ac > PI, SweepDirection.Clockwise, true, false);
                c.QuadraticBezierTo(Polar(rC, start + Half(rC)), Polar(rA, start + Half(rA)), true, false);
            }
            geo.Freeze();
            return geo;
        }
    }

    public Petal[] Petals { get; }
    public StreamGeometry[] Paths { get; }
    public int InnerCount { get; }
    public double Radius => Petals.Length > 8 ? 196.92 : 125.92;
    public double Side => Ceiling(2 * (Radius + 60.08));
    public WheelLayout(int count)
    {
        InnerCount = count <= 8 ? count : Clamp((int)Round(count * 84.08 / (84.08 + 157.52), MidpointRounding.AwayFromZero), 3, count - 3);
        Petals = new Petal[count];
        Paths = new StreamGeometry[count];
        for (int i = 0; i < count; i++)
        {
            bool inner = i < InnerCount;
            double step = 2 * PI / (inner ? InnerCount : count - InnerCount);
            double angle = (count == 3 ? PI : PI / 2) - (inner ? i : i - InnerCount) * step;
            Petals[i] = new(angle, step, inner ? 48.64 : 124.52, inner ? 119.52 : 190.52);
            Paths[i] = Petals[i].Path();
        }
    }

    public int Index(Point relative, int previous = -1)
    {
        double r = ((Vector)relative).Length;
        if (Petals.Length == 0) return -1;
        bool inner = r is >= 48.14 and <= 120.02;
        if (!inner && (Petals.Length <= 8 || r is < 124.02 or > 191.02)) return -1;
        int first = inner ? 0 : InnerCount, count = inner ? InnerCount : Petals.Length - first;
        double a = Petals[first].Angle - Atan2(-relative.Y, relative.X);
        int slot = first + ((int)Round(a / Petals[first].Sector) % count + count) % count;
        if (Paths[slot].FillContains(relative, .02, ToleranceType.Absolute)) return slot;
        return previous >= first && previous < first + count ? previous : -1;
    }

    public static double Spring(double seconds)
    {
        double x = Max(0, seconds) * 2 * PI / .3;
        double s = 1 - (1 + .5 * x) * Exp(-x);
        return s >= .998 ? 1 : s;
    }

    public static double Smooth(double progress)
    {
        double t = Clamp(progress, 0, 1);
        return t * t * (3 - 2 * t);
    }
}
