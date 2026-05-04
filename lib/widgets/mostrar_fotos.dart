import 'package:flutter/material.dart';
import 'dart:io';

class MostrarFotos extends StatefulWidget {
  final List<String> fotos;
  final ThemeData theme;

  const MostrarFotos({super.key, required this.fotos, required this.theme});

  @override
  State<MostrarFotos> createState() => _MostrarFotosState();
}

class _MostrarFotosState extends State<MostrarFotos> {
  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: widget.fotos.isNotEmpty,
      child: SizedBox(
        height: widget.fotos.isNotEmpty ? 100 : 0,
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: GridView.builder(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: widget.fotos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              final fotoPath = widget.fotos[index];
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      File(fotoPath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          widget.fotos.removeAt(index);
                        });
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(Icons.close, size: 16),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
