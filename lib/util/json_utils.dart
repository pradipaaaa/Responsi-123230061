String readString(Map<String, dynamic> json, String key) {
  return json[key]?.toString().trim() ?? '';
}
