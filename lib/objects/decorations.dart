import 'package:flutter/material.dart';
import 'dart:io';

InputDecoration standardDecoration(String text) {
  return InputDecoration(
    label: Text(text),
    border: OutlineInputBorder(),
    filled: true,
    fillColor: Colors.white,
  );
}

Widget botaoFoto(ThemeData theme) {
  return Padding(
    padding: const EdgeInsets.only(left: 20, right: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(Icons.camera_alt),
        Text(
          'Tirar Foto',
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
