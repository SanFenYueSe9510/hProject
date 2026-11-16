extends Control

var arena: Node2D
var font: Font
var show_log := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = ThemeDB.fallback_font


func _draw() -> void:
	if arena == null or font == null:
		return
	var state = arena.state
	var text := Color("dce6f2")
	var muted := Color("8999ae")
	var gold := Color("e8c477")
	draw_style_box(_style(Color("0d1420")), Rect2(0, 0, 1280, 82))
	draw_string(font, Vector2(32, 31), "DT-001  /  战斗稳定性原型", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, gold)
	draw_string(font, Vector2(32, 58), "《血色觉醒》 · 先看清重击，再决定连到第几段", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, muted)
	var context: String = ConfigContext(state)
	draw_string(font, Vector2(714, 31), "当前局势", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, muted)
	draw_string(font, Vector2(714, 58), context, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, text)
	_draw_meter(Vector2(32, 156), 252, state.player_stability, "我方", Color("5bc0eb"))
	_draw_meter(Vector2(32, 196), 252, arena.player_hp, "血量", Color("e0524d"))
	_draw_meter(Vector2(996, 156), 252, state.boss_stability, "敌方", Color("da655f"))
	var exposure: String = state.player_exposure
	var exposure_color := Color("dce6f2")
	if exposure == "High":
		exposure_color = Color("ffc857")
	elif exposure == "Deep":
		exposure_color = Color("ff6b5f")
	_text(Vector2(32, 213), "状态  " + ConfigLabel(state.player_stability), 17, text)
	_text(Vector2(32, 240), "暴露  " + ExposureLabel(exposure), 17, exposure_color)
	_text(Vector2(32, 267), "能量  " + str(arena.player_energy) + (" / 无限" if arena.infinite_energy else ""), 17, text)
	_text(Vector2(32, 294), "K 模式  " + ("A 读招转换" if arena.spell_mode == "A" else "B 冲回重返"), 15, muted)
	_text(Vector2(996, 213), "状态  " + ("失稳" if state.boss_opportunity_remaining > 0.0 else ConfigLabel(state.boss_stability)), 17, text)
	_text(Vector2(996, 240), "重击  " + BossPhaseLabel(arena.boss_phase) + ("（追踪中）" if arena.boss_phase == "Telegraph" and arena.boss_lunge else ""), 17, text)
	_text(Vector2(996, 267), "暂停回复  " + ("是" if state.boss_recovery_locked else "否"), 17, text)
	if arena.spell_reentry_remaining > 0.0:
		var hint: String = "读招成功：按 J 回第三段" if arena.spell_mode == "A" else "法术转换：按 J 冲回第三段"
		_center_text(Vector2(640, 313), "%s（%.1f 秒）" % [hint, arena.spell_reentry_remaining], 16, Color("82d9ff"))
	if state.boss_opportunity_remaining > 0.0:
		_center_text(Vector2(640, 181), "敌方失稳 · 机会 %.2f 秒" % state.boss_opportunity_remaining, 23, gold)
		_center_text(Vector2(640, 208), "按 J 继续压制 / 按 L 快速爆发 / 移动调整", 16, text)
	elif state.player_break_remaining > 0.0:
		_center_text(Vector2(640, 181), "我方失稳 · 恢复 %.2f 秒" % state.player_break_remaining, 23, Color("ff907c"))
		_center_text(Vector2(640, 208), "先失控，后半段可移动，随后恢复行动", 16, text)
	else:
		_center_text(Vector2(640, 181), CurrentActionLabel(arena.current_action), 22, text)
		_center_text(Vector2(640, 208), arena._commitment_label(), 16, exposure_color)
	if arena.current_action != "":
		var action: String = arena.current_action
		_center_text(Vector2(640, 237), "%s  |  %.2f / %.2f 秒" % [ActionRole(action), arena.action_elapsed, arena.action_duration], 16, muted)
		var progress := clampf(arena.action_elapsed / arena.action_duration, 0.0, 1.0)
		draw_rect(Rect2(520, 251, 240, 5), Color("2c3747"))
		draw_rect(Rect2(520, 251, 240 * progress, 5), exposure_color)
		if arena.Config.ATTACKS.has(action):
			var threshold: float = arena.Config.ATTACKS[action].threshold
			if threshold >= 0.0:
				var marker: float = 520.0 + 240.0 * threshold / arena.action_duration
				draw_line(Vector2(marker, 247), Vector2(marker, 260), gold, 2.0)
	if arena.action_pressure > 0.0:
		_center_text(Vector2(640, 284), "本次压力  %.0f" % arena.action_pressure, 15, muted)
	draw_style_box(_style(Color("0b111b")), Rect2(0, 666, 1280, 54))
	_text(Vector2(32, 689), "WASD 移动　J 普攻（按住连击）　K 法术　L 爆发　空格 退出", 17, text)
	_text(Vector2(32, 711), "1～5 测试场景　R 重置　F3 日志　H 连击辅助　T 法术模式　F4 位移　F5 伤害　Esc 退出", 15, muted)
	_text(Vector2(1000, 704), "F3 收起日志" if show_log else "F3 查看日志", 16, gold)
	if show_log:
		_draw_event_log()
	if arena.defeat:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.03, 0.05, 0.55))
		_center_text(Vector2(640, 340), "战败 · 血量耗尽", 34, Color("ff6b5f"))
		_center_text(Vector2(640, 384), "按 R 重新开始", 18, Color("dce6f2"))


func _draw_meter(position: Vector2, width: float, value: float, label: String, color: Color) -> void:
	_text(position + Vector2(0, -17), label + "  稳定值", 15, Color("8999ae"))
	draw_rect(Rect2(position, Vector2(width, 16)), Color("202c3b"))
	draw_rect(Rect2(position, Vector2(width * value / 100.0, 16)), color)
	var threshold_x: float = position.x + width * 0.36
	draw_line(Vector2(threshold_x, position.y - 3), Vector2(threshold_x, position.y + 19), Color("f0d493"), 2.0)
	_text(position + Vector2(width - 42, 14), "%03d" % roundi(value), 17, Color("f4f7fb"))


func _draw_event_log() -> void:
	var rect := Rect2(716, 308, 532, 340)
	draw_style_box(_style(Color(0.03, 0.06, 0.10, 0.97)), rect)
	_text(Vector2(736, 335), "压力结算记录", 18, Color("e8c477"))
	var y := 366.0
	if arena.event_logger.recent_entries.is_empty():
		_text(Vector2(736, y), "尚未发生压力结算。", 15, Color("8999ae"))
	for entry in arena.event_logger.recent_entries:
		var actor: String = "我方" if entry.actor == "Player" else "敌方"
		var action: String = "重击" if entry.action == "Heavy" else str(entry.action)
		_text(Vector2(736, y), "%s  %s  %s" % [actor, action, ConfigLabel(entry.stability_after)], 16, Color("dce6f2"))
		_text(Vector2(736, y + 21), "%s / %s  ·  %.0f → %.0f  (-%g)" % [entry.commitment, ExposureLabel(entry.exposure), entry.stability_before, entry.stability_after, entry.effective_pressure], 14, Color("8999ae"))
		y += 62.0
		if y > 620.0:
			break


func ConfigContext(state) -> String:
	var english: String = arena.Config.decision_context(state.player_stability, state.boss_stability)
	var translations := {
		"Setup": "建立节奏", "Pressure Advantage": "压力优势", "Aggression Window": "进攻窗口",
		"Recovery Bias": "偏向恢复", "Contested": "双方对抗", "Conditional Commit": "条件性承诺",
		"Recovery Pressure": "恢复压力", "Defensive / Gamble": "防守或冒险", "Break Race": "失稳竞赛",
	}
	return translations.get(english, "重新进入战斗")


func ConfigLabel(value: float) -> String:
	var english: String = arena.Config.stability_label(value)
	var translations := {"Stable": "稳定", "Pressured": "受压", "Unstable": "不稳定", "Break": "失稳"}
	return translations.get(english, english)


func ExposureLabel(value: String) -> String:
	var translations := {"Normal": "普通 ×1.00", "High": "高 ×1.35", "Deep": "深 ×1.60"}
	return translations.get(value, value)


func BossPhaseLabel(value: String) -> String:
	var translations := {"Idle": "等待", "Telegraph": "重击前摇", "Active": "第一段", "Followup": "追压前摇", "Recover": "收招 / 反击"}
	if arena.boss_phase == "Telegraph" and arena.boss_attack == "Sweep":
		return "横扫前摇"
	if arena.boss_phase == "Active" and arena.boss_attack == "Sweep":
		return "横扫"
	return translations.get(value, value)


func ActionRole(value: String) -> String:
	var translations := {"A1": "第一段 · 起手", "A2": "第二段 · 延展", "A3": "第三段 · 高承诺", "A4": "第四段 · 重击收尾", "Spell": "法术 · 拉开距离", "Burst": "爆发 · 蓄力结算", "Reentry": "冲回 · 重返第三段"}
	return translations.get(value, value)


func CurrentActionLabel(value: String) -> String:
	var translations := {"": "自由行动", "Spell": "法术 · 转换", "Burst": "爆发 · 结算", "Reentry": "冲回 · 重返"}
	return translations.get(value, value)


func _text(position: Vector2, text: String, size: int, color: Color) -> void:
	draw_string(font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _center_text(position: Vector2, text: String, size: int, color: Color) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_text(position - Vector2(width * 0.5, 0), text, size, color)


func _style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color("29364a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	return style
