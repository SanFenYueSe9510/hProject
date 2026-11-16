class_name DTEventLogger
extends RefCounted

const HEADERS := [
	"timestamp", "actor", "action", "commitment", "exposure",
	"base_pressure", "effective_pressure", "stability_before",
	"stability_after", "result_state", "break_triggered", "opportunity_created",
]

var path := "user://dt001_events.csv"
var recent_entries: Array[Dictionary] = []
var file: FileAccess


func open() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--log-path="):
			path = argument.trim_prefix("--log-path=")
	file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot open DT-001 event log: " + path)
		return
	file.store_csv_line(PackedStringArray(HEADERS))
	file.flush()
	print("DT-001 event log: ", ProjectSettings.globalize_path(path))


func record(entry: Dictionary) -> void:
	recent_entries.push_front(entry)
	if recent_entries.size() > 8:
		recent_entries.resize(8)
	if file == null:
		return
	var values := PackedStringArray()
	for header in HEADERS:
		values.append(str(entry.get(header, "")))
	file.store_csv_line(values)
	file.flush()


func close() -> void:
	if file != null:
		file.close()
		file = null
