import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum ValidationType { email, pan, username, phone, pin, amount }

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final Color? filledColor;
  final bool? filled;
  final TextInputType keyboardType;
  final bool obscureText;
  final ValidationType validationType;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final Function(String)? onFieldSubmitted;

  CustomTextFormField({
    required this.controller,
    this.filled,
    this.filledColor = Colors.grey, // Set default filled color to grey
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    required this.validationType,
    this.focusNode,
    this.nextFocusNode,
    this.onFieldSubmitted,
  });

  // Regex patterns
  final String _alphanumericPattern = r'^[a-zA-Z0-9 _ ]+$';
  final String _panPattern = r'^[A-Z]{5}[0-9]{4}[A-Z]$';
  final String _emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$';
  final String _phonePattern = r'^[0-9]{10}$';
  final String _pinPattern = r'^[0-9]{6}$';
  final String _amountPattern = r'^\d{1,8}$';

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: TextStyle(color: Colors.black),
      controller: controller,
      keyboardType: _getKeyboardType(),
      obscureText: obscureText,
      inputFormatters: _getInputFormatters(),
      textCapitalization: validationType == ValidationType.pan ? TextCapitalization.characters : TextCapitalization.none,
      focusNode: focusNode,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        hintText: hintText,
        filled: filled ?? true, // Enable filling by default if not provided
        fillColor: filledColor, // Use the provided filled color or default to grey
      ),
      onFieldSubmitted: (value) {
        if (onFieldSubmitted != null) {
          onFieldSubmitted!(value);
        }
        if (nextFocusNode != null) {
          FocusScope.of(context).requestFocus(nextFocusNode);
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field cannot be empty';
        }

        switch (validationType) {
          case ValidationType.email:
            if (!RegExp(_emailPattern).hasMatch(value)) {
              return 'Invalid email format';
            }
            break;
          case ValidationType.pan:
            if (!RegExp(_panPattern).hasMatch(value)) {
              return 'Invalid PAN format';
            }
            break;
          case ValidationType.username:
            if (!RegExp(_alphanumericPattern).hasMatch(value)) {
              return 'Only alphanumeric characters, spaces, and underscores are allowed';
            }
            break;
          case ValidationType.phone:
            if (!RegExp(_phonePattern).hasMatch(value)) {
              return 'Invalid phone number format';
            }
            break;
          case ValidationType.pin:
            if (!RegExp(_pinPattern).hasMatch(value)) {
              return 'PIN must be exactly 6 digits';
            }
            break;
          case ValidationType.amount:
            if (!RegExp(_amountPattern).hasMatch(value)) {
              return 'Amount must be up to 8 digits';
            }
            break;
        }

        return null;
      },
    );
  }

  TextInputType _getKeyboardType() {
    switch (validationType) {
      case ValidationType.email:
        return TextInputType.emailAddress;
      case ValidationType.pan:
        return TextInputType.text;
      case ValidationType.phone:
        return TextInputType.phone;
      case ValidationType.pin:
      case ValidationType.amount:
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }
  List<TextInputFormatter> _getInputFormatters() {
    List<TextInputFormatter> formatters = [
      LengthLimitingTextInputFormatter(30),
      FilteringTextInputFormatter.deny(RegExp(
          r'[\u{1F600}-\u{1F64F}]|[\u{1F300}-\u{1F5FF}]|[\u{1F680}-\u{1F6FF}]|[\u{1F700}-\u{1F77F}]|[\u{2600}-\u{26FF}]|[\u{2700}-\u{27BF}]|[\u{1F900}-\u{1F9FF}]|[\u{1FA70}-\u{1FAFF}]|[\u{1F780}-\u{1F7FF}]|[\u{1F800}-\u{1F8FF}]',
          unicode: true)),
      FilteringTextInputFormatter.deny(RegExp(r'(\.\.+)|[^a-zA-Z0-9@._ ]')),
    ];

    switch (validationType) {
      case ValidationType.pan:
        formatters.add(FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')));
        formatters.add(LengthLimitingTextInputFormatter(10));
        break;
      case ValidationType.pin:
        formatters.add(FilteringTextInputFormatter.digitsOnly);
        formatters.add(LengthLimitingTextInputFormatter(6));
        break;
      case ValidationType.phone:
        formatters.add(FilteringTextInputFormatter.digitsOnly);
        formatters.add(LengthLimitingTextInputFormatter(10));
        break;
      case ValidationType.amount:
        formatters.add(FilteringTextInputFormatter.digitsOnly);
        formatters.add(LengthLimitingTextInputFormatter(8));
        break;
      default:
        break;
    }

    return formatters;
  }
}
