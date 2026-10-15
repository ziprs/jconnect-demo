String _pad2(int v) => v.toString().padLeft(2, '0');

/// "10/12/2022 12:00 WIB" seperti di Figma.
String formatWaktu(DateTime t) => '${_pad2(t.day)}/${_pad2(t.month)}/${t.year} ${_pad2(t.hour)}:${_pad2(t.minute)} WIB';
