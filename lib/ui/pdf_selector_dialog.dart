import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';

class _PdfSelectorDialog extends StatefulWidget {
  final List<XFile> files;
  
  const _PdfSelectorDialog({required this.files});
  
  @override
  State<_PdfSelectorDialog> createState() => _PdfSelectorDialogState();
}

class _PdfSelectorDialogState extends State<_PdfSelectorDialog> {
  final Set<XFile> _selected = {};
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Найдено ${widget.files.length} PDF файлов'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selected.addAll(widget.files);
                    });
                  },
                  child: const Text('Выбрать все'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selected.clear();
                    });
                  },
                  child: const Text('Очистить'),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: widget.files.length,
                itemBuilder: (context, index) {
                  final file = widget.files[index];
                  final name = file.path.split(Platform.pathSeparator).last;
                  final isSelected = _selected.contains(file);
                  
                  return CheckboxListTile(
                    title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      file.path,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selected.add(file);
                        } else {
                          _selected.remove(file);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _selected.isEmpty 
            ? null 
            : () => Navigator.pop(context, _selected.toList()),
          child: Text('Добавить (${_selected.length})'),
        ),
      ],
    );
  }
}