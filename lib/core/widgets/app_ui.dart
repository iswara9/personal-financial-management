import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The shared vocabulary of the FinLife interface.
///
/// Every page in the design is built from the same handful of shapes: a serif
/// page header, a tinted hero, bordered cards introduced by a pastel icon
/// chip, stat tiles, pill badges and a cream tip strip at the foot. Having
/// them here rather than re-expressed per screen is what keeps the radii,
/// paddings and tints identical across seven pages — and it means a change to
/// the look is one edit, not seven.
///
/// Nothing in this file knows anything about money, periods or the database.

/// Standard gutter between cards and around page content.
const double kGutter = 20;

/// Page content never stretches past this. On a wide monitor a 2,400px-wide
/// table is unreadable; the reference keeps everything in a centred column.
const double kMaxContentWidth = 1360;

/// A circular pastel disc holding an icon.
///
/// Introduces every card title and every category row. The pairing of a soft
/// fill with a saturated version of the same hue is the design's main device
/// for making a dense page feel calm.
class IconChip extends StatelessWidget {
  final IconData icon;
  final Color? background;
  final Color? foreground;
  final double size;

  const IconChip({
    super.key,
    required this.icon,
    this.background,
    this.foreground,
    this.size = 40,
  });

  /// Picks a stable colour from the category palette based on [name], so a
  /// category looks the same everywhere it appears.
  factory IconChip.forName(
    String name, {
    required IconData icon,
    double size = 40,
  }) {
    final i = AppColors.accentIndexFor(name);
    return IconChip(
      icon: icon,
      background: AppColors.categorySoft[i],
      foreground: AppColors.categoryInk[i],
      size: size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = background ??
        (theme.brightness == Brightness.light
            ? AppColors.lightPrimarySoft
            : AppColors.darkPrimarySoft);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.5,
        color: foreground ?? theme.colorScheme.primary,
      ),
    );
  }
}

/// The serif title and subtitle that opens every page, with optional actions
/// pinned to the right.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// Buttons shown at the trailing edge. They wrap under the title on a
  /// narrow window rather than squeezing it.
  final List<Widget> actions;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: theme.textTheme.headlineLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: theme.textTheme.bodyMedium?.copyWith(
                color: _muted(context),
              )),
        ],
      ],
    );

    if (actions.isEmpty) return titleBlock;

    return LayoutBuilder(
      builder: (context, c) {
        // Below this the title and a row of buttons cannot share a line
        // without the title ellipsising to nothing.
        if (c.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 10, children: actions),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 16),
            Wrap(spacing: 10, runSpacing: 10, children: actions),
          ],
        );
      },
    );
  }
}

/// The tinted banner under a page header: a serif headline, a line of
/// supporting copy, and an optional italic pull-quote at the trailing edge.
///
/// Decorative, and it knows it. The reference uses it to give each page a
/// moment of calm before the numbers start.
class HeroBanner extends StatelessWidget {
  /// Optional: the Investments banner in the reference carries figures only.
  final String? headline;
  final String? body;

  /// Shown in italic serif, set off by a rule, at the right. Dropped on a
  /// narrow window — it is the first thing that should go.
  final String? quote;

  /// Figures laid along the banner, as on the Investments and Goals pages.
  final List<Widget> stats;

  const HeroBanner({
    super.key,
    this.headline,
    this.body,
    this.quote,
    this.stats = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: light
              ? const [Color(0xFFFDEDF3), Color(0xFFFBF2EC)]
              : const [Color(0xFF2E1B29), Color(0xFF261A22)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final narrow = c.maxWidth < 620;
          final main = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (headline != null)
                Text(headline!, style: theme.textTheme.headlineMedium),
              if (body != null) ...[
                if (headline != null) const SizedBox(height: 6),
                Text(
                  body!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _muted(context),
                  ),
                ),
              ],
              if (stats.isNotEmpty) ...[
                if (headline != null || body != null)
                  const SizedBox(height: 20),
                Wrap(spacing: 36, runSpacing: 18, children: stats),
              ],
            ],
          );

          if (quote == null || narrow) return main;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: main),
              const SizedBox(width: 28),
              Container(
                constraints: const BoxConstraints(maxWidth: 150),
                padding: const EdgeInsets.only(left: 24),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
                child: PullQuote(quote!),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Italic serif, muted. The design's recurring aside.
class PullQuote extends StatelessWidget {
  final String text;
  final TextAlign align;

  const PullQuote(this.text, {super.key, this.align = TextAlign.start});

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontFamily: kDisplayFont,
          fontStyle: FontStyle.italic,
          fontSize: 15,
          height: 1.4,
          color: _muted(context),
        ),
      );
}

/// A card wrapping a scrollable table: a tinted heading band pinned to the
/// top, the rows scrolling beneath it.
///
/// [SectionCard] cannot do this job. It sizes to its child, so the rows would
/// have to be a shrink-wrapped list and the page would scroll as a whole,
/// taking the column headings off screen with it. Here the card fills the
/// space it is given and only the rows move.
class TableCard extends StatelessWidget {
  /// The column headings. Sits in a tinted band that does not scroll.
  final Widget? header;

  /// Optional title row above the headings.
  final Widget? title;

  /// The scrollable body — normally a [ListView].
  final Widget child;

  const TableCard({
    super.key,
    this.header,
    this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: title,
            ),
          if (header != null)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              decoration: BoxDecoration(
                color: light
                    ? AppColors.lightBackground
                    : AppColors.darkSurfaceRaised,
                border: Border(
                  bottom: BorderSide(color: theme.colorScheme.outline),
                  top: title != null
                      ? BorderSide(color: theme.colorScheme.outline)
                      : BorderSide.none,
                ),
              ),
              child: header,
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A bordered white card introduced by an icon chip, a serif title and a line
/// of explanation — the unit almost every page is assembled from.
class SectionCard extends StatelessWidget {
  final IconData? icon;
  final Color? iconBackground;
  final Color? iconForeground;
  final String? title;
  final String? subtitle;

  /// Shown at the trailing edge of the header row — a "View all" link, a
  /// count, a segmented control.
  final Widget? trailing;

  final Widget child;

  /// Padding around [child]. Set to zero where the child is a list that
  /// should run to the card's edges.
  final EdgeInsetsGeometry contentPadding;

  const SectionCard({
    super.key,
    this.icon,
    this.iconBackground,
    this.iconForeground,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.contentPadding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasHeader = title != null || trailing != null;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    IconChip(
                      icon: icon!,
                      background: iconBackground,
                      foreground: iconForeground,
                    ),
                    const SizedBox(width: 14),
                  ],
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title!, style: theme.textTheme.titleLarge),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ),
          Padding(
            padding: hasHeader
                ? contentPadding
                : contentPadding.add(const EdgeInsets.only(top: 20)),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A headline figure with a label, an icon chip and an optional change badge.
///
/// Used in the row of totals at the top of most pages. The figure is set in
/// the display serif, which is the main reason the numbers read as the
/// subject of the page rather than as table data.
class StatTile extends StatelessWidget {
  final IconData icon;
  final Color? iconBackground;
  final Color? iconForeground;
  final String label;
  final String value;
  final String? caption;

  /// e.g. "+12,5%". Green when [deltaPositive], clay when not.
  final String? delta;
  final bool deltaPositive;

  /// Renders without the surrounding card, for use inside a [HeroBanner].
  final bool bare;

  /// Makes the whole card tappable — for a figure that can be broken down
  /// further. A chevron appears beside the label so it reads as openable.
  final VoidCallback? onTap;

  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.delta,
    this.deltaPositive = true,
    this.iconBackground,
    this.iconForeground,
    this.bare = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final body = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconChip(
          icon: icon,
          background: iconBackground,
          foreground: iconForeground,
          size: bare ? 44 : 38,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (delta != null) ...[
                    const SizedBox(width: 8),
                    StatusBadge(
                      delta!,
                      tone: deltaPositive
                          ? StatusTone.positive
                          : StatusTone.negative,
                      dense: true,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              // Shrinks rather than wraps or overflows: nine-figure rupiah in
              // a narrow column is the normal case here, not the edge case.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: bare
                      ? theme.textTheme.headlineLarge
                      : theme.textTheme.headlineMedium,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  caption!,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        // Trailing rather than beside the label: this Row is already as tall
        // as the icon chip, so a chevron here adds no height. Next to the
        // label it made every tappable tile a few pixels taller than the
        // rest.
        if (onTap != null) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: theme.textTheme.bodySmall?.color,
          ),
        ],
      ],
    );

    if (bare) return body;
    final card = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: body,
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: card,
    );
  }
}

/// How a [StatusBadge] reads.
enum StatusTone { neutral, positive, warning, negative, brand }

/// The small rounded pills that label state: "Within budget", "Near limit",
/// "In progress", "+4,2%".
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusTone tone;
  final bool dense;

  const StatusBadge(
    this.label, {
    super.key,
    this.tone = StatusTone.neutral,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    final (Color fg, Color bg) = switch (tone) {
      StatusTone.positive => (AppColors.income, AppColors.incomeSoft),
      StatusTone.warning => (AppColors.warning, AppColors.warningSoft),
      StatusTone.negative => (AppColors.expense, AppColors.expenseSoft),
      StatusTone.brand => (
          light ? AppColors.lightPrimaryText : AppColors.darkPrimary,
          light ? AppColors.lightPrimarySoft : AppColors.darkPrimarySoft,
        ),
      StatusTone.neutral => (
          _muted(context),
          light ? const Color(0xFFF4EFF1) : const Color(0xFF2C2129),
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 2 : 4,
      ),
      decoration: BoxDecoration(
        // Opaque in light, translucent in dark: the soft tints are mixed for
        // a white ground and turn muddy over the plum card.
        color: light ? bg : fg.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: kBodyFont,
          fontSize: dense ? 11 : 11.5,
          fontWeight: FontWeight.w600,
          color: light ? fg : fg,
          height: 1.3,
        ),
      ),
    );
  }
}

/// A rounded progress bar on a soft track, as used for budgets and goals.
class MetricBar extends StatelessWidget {
  /// 0..1. Values above 1 are clamped — an over-budget bar is full, and the
  /// overspend is told in words beside it rather than by a bar that cannot
  /// render it.
  final double value;
  final Color? color;
  final double height;

  const MetricBar({
    super.key,
    required this.value,
    this.color,
    this.height = 8,
  });

  /// The design's convention: sage under 70%, gold approaching the limit,
  /// clay once it is passed.
  static Color toneFor(double fraction) {
    if (fraction >= 1) return AppColors.error;
    if (fraction >= 0.85) return AppColors.expense;
    if (fraction >= 0.7) return AppColors.warning;
    return AppColors.income;
  }

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor:
            light ? AppColors.lightTrack : AppColors.darkTrack,
        valueColor: AlwaysStoppedAnimation(
          color ?? Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// The cream strip at the foot of most pages: an icon, a bolded line, a line
/// of explanation, and sometimes an action.
class TipStrip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  const TipStrip({
    super.key,
    this.icon = Icons.lightbulb_outline,
    required this.title,
    this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: light ? const Color(0xFFFDF4E9) : const Color(0xFF2A2119),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: AppColors.warning),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (body != null) ...[
                  const SizedBox(height: 2),
                  Text(body!, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 16),
            action!,
          ],
        ],
      ),
    );
  }
}

/// A row of pill filters, one of which is selected.
class PillFilters<T> extends StatelessWidget {
  final List<(T value, String label)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  const PillFilters({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, label) in options)
          _Pill(
            label: label,
            selected: value == selected,
            light: light,
            onTap: () => onSelected(value),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool light;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.light,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: kBodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : _muted(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular progress ring with a figure in the middle.
///
/// The centre defaults to a percentage, which is what a savings goal wants.
/// Pass [label] where a count reads better — "3/5" on a checklist says how
/// much is left in a way "60%" does not.
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final Color color;

  /// Overrides the percentage in the centre.
  final String? label;

  const ProgressRing({
    super.key,
    required this.value,
    required this.color,
    this.size = 84,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value.clamp(0.0, 1.0),
              strokeWidth: size * 0.1,
              strokeCap: StrokeCap.round,
              backgroundColor: theme.brightness == Brightness.light
                  ? AppColors.lightTrack
                  : AppColors.darkTrack,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          Text(
            label ?? '${(value * 100).round()}%',
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: size * 0.24,
            ),
          ),
        ],
      ),
    );
  }
}

/// A legend entry: a coloured dot, a name, a share and an amount — the row
/// beside every donut in the design.
class LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String? share;
  final String? amount;

  const LegendRow({
    super.key,
    required this.color,
    required this.label,
    this.share,
    this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (share != null) ...[
            const SizedBox(width: 8),
            Text(share!, style: theme.textTheme.bodySmall),
          ],
          if (amount != null) ...[
            const SizedBox(width: 14),
            Text(
              amount!,
              style: theme.textTheme.titleSmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Centres page content and applies the standard gutter.
class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(kGutter, kGutter, kGutter, 40),
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: padding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      );
}

Color _muted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? AppColors.lightOnSurfaceMuted
        : AppColors.darkOnSurfaceMuted;
