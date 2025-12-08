import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';

//typedef Validation = String? Function(String?)?;

class CustomTextFormField extends ConsumerStatefulWidget {
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final bool autofocus;
  final void Function()? onClear;
  final double? borderWidth;

  final int? maxLength;
  final bool clearVisible;
  final void Function(String text)? onChanged;
  final void Function(String text)? onFieldSubmitted;

  final bool? readOnly;

  final TextEditingController? controller;
  final String? initialValue;

  final Icon? prefixIcon;
  final EdgeInsets? contentPadding;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  final String? labelText;

  // final FormFieldSetter? onSaved;
  final FormFieldValidator? validator;
  final int? maxLines;
  final void Function()? onEditingComplete;

  final int? minLines;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final Color? defaultBorderColor;
  final Function(PointerDownEvent event)? onTapOutside;
  final Color? hintColor;
  final Color? fillColor;
  const CustomTextFormField({
    this.onTapOutside,
    this.hintColor,
    this.fillColor,
    this.borderWidth,
    this.defaultBorderColor,
    this.clearVisible = false,
    super.key,
    this.onClear,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.autofocus = false,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.contentPadding,
    this.prefixIcon,
    this.inputFormatters,
    this.keyboardType,
    this.readOnly,
    this.onFieldSubmitted,
    this.validator,
    this.labelText,
    // this.onSaved,
    this.maxLines,
    this.minLines = 1,
    this.textInputAction,
    this.focusNode,
    this.onEditingComplete,
    this.maxLength,
  });

  @override
  ConsumerState<CustomTextFormField> createState() =>
      _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends ConsumerState<CustomTextFormField> {
  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    var borderStyle = OutlineInputBorder(
      /// 테두리 삭제
      // borderSide: BorderSide(
      //   width: widget.borderWidth ?? 1,
      //   color: widget.defaultBorderColor ?? theme.color.hint.withOpacity(0.7),
      // ),

      /// 테두리 둥글게
      borderRadius: BorderRadius.circular(8),
    );

    return TextFormField(
      onTapOutside: widget.onTapOutside,
      maxLength: widget.maxLength,
      onEditingComplete: widget.onEditingComplete,
      focusNode: widget.focusNode,
      textInputAction: widget.textInputAction,
      maxLines: widget.minLines == 1 ? 1 : widget.maxLines,
      minLines: widget.minLines,

      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      readOnly: widget.readOnly ?? false,

      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      controller: widget.controller,
      initialValue: widget.initialValue,
      onChanged: widget.onChanged,
      //화면에 들어가자마자 포커스를 자동을 넣어줄지 여부
      autofocus: widget.autofocus,
      //비밀번호 작성시 사용.
      obscureText: widget.obscureText,
      //커서 컬러
      // cursorColor: PRIMARY_COLOR,
      //커서 시작 부분 밀기.
      style: theme.typo.body1,

      // onSaved: widget.onSaved,
      decoration: InputDecoration(
        isDense: true,
        contentPadding:
            widget.contentPadding ??
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        prefixIcon: widget.prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: widget.prefixIcon,
              )
            : null,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        hintText: widget.hintText,
        errorText: widget.errorText,
        labelText: widget.labelText,
        labelStyle: theme.typo.body1,

        //힌트 스타일
        hintStyle: theme.typo.body1.copyWith(
          color:
              widget.hintColor ??
              theme.color.textSecondary.withValues(alpha: 0.6),
          fontWeight: FontWeight.normal,
        ),
        fillColor: widget.fillColor ?? theme.color.hintBackground,
        //false - 배경색 없음
        //true - 배경색 있음
        // filled: widget.readOnly??false ? false :true,
        filled: true,
        //모든 Input 상태의 기본 스타일 세팅
        border: borderStyle,
        disabledBorder: borderStyle,
        focusedBorder: borderStyle.copyWith(
          borderSide: const BorderSide(color: Colors.transparent, width: 0),
        ),
        enabledBorder: borderStyle.copyWith(
          borderSide: const BorderSide(color: Colors.transparent, width: 0),
        ),
        suffixIcon:
            widget.clearVisible &&
                widget.controller != null &&
                widget.controller!.text.isNotEmpty
            ? Button(
                icon: 'close',
                type: ButtonType.flat,
                onPressed: () {
                  setState(() {
                    if (widget.onChanged != null) {
                      widget.onChanged!('');
                    }
                    widget.controller!.clear();
                    widget.onClear?.call();
                  });
                },
              )
            : null,
      ),
    );
  }
}
