import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AnswerButton extends StatefulWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.showResult,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final bool showResult;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton> {
  bool _pressed = false;

  Color _backgroundColor() {
    if (!widget.showResult) return AppColors.white;
    if (widget.isCorrect) return AppColors.correctGreen;
    if (widget.isSelected) return AppColors.wrongRed;
    return AppColors.white;
  }

  Color _borderColor() {
    if (!widget.showResult) return AppColors.border;
    if (widget.isCorrect) return AppColors.correctGreen;
    if (widget.isSelected) return AppColors.wrongRed;
    return AppColors.border;
  }

  Color _textColor() {
    if (!widget.showResult) return AppColors.ink;
    if (widget.isCorrect || widget.isSelected) return AppColors.white;
    return AppColors.mutedInk;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      child: Material(
        color: _backgroundColor(),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: widget.enabled ? widget.onTap : null,
          onHighlightChanged: (value) {
            if (!widget.enabled) return;
            setState(() => _pressed = value);
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderColor(), width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _textColor(),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (widget.showResult && widget.isCorrect)
                  const Icon(Icons.check_circle, color: AppColors.white)
                else if (widget.showResult && widget.isSelected)
                  const Icon(Icons.cancel, color: AppColors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
