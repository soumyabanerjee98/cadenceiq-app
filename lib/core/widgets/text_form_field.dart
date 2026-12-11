import 'package:material_ui/material_ui.dart';

class CustomTextFormField extends StatefulWidget {
  final String label;
  final String initialValue;
  final Function(String value) onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool obsecureText;
  final int? maxLines;
  final String? hintText;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  const CustomTextFormField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.maxLines,
    this.hintText,
    this.obsecureText = false,
    this.textInputAction,
    this.onFieldSubmitted,
    this.focusNode,
    this.autofillHints,
    this.autocorrect = true,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  final TextEditingController _controller = TextEditingController();
  bool obsecureField = true;

  void toggleVisibility() {
    setState(() {
      obsecureField = !obsecureField;
    });
  }

  @override
  void initState() {
    _controller.text = widget.initialValue;
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _controller,
        focusNode: widget.focusNode,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onFieldSubmitted,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        autocorrect: widget.autocorrect,
        maxLines: widget.maxLines ?? 1,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hintText,
          alignLabelWithHint: true,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.obsecureText
              ? IconButton(
                  onPressed: toggleVisibility,
                  icon: Icon(
                    obsecureField
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                )
              : widget.suffixIcon,
        ),
        obscureText: widget.obsecureText ? obsecureField : false,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
      ),
    );
  }
}
