extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Interface text is mostly hard-coded Chinese, so translated labels must not
	# follow an English OS locale and mix languages on one screen.
	check(TranslationServer.get_locale().begins_with("zh"), "game locale is locked to Chinese regardless of OS locale")
	check(tr("ROGUE_RESULT_EYEBROW") == "本次航行记录", "result eyebrow stays Chinese")
	check(tr("ROGUE_RESULT_TITLE") == "返回主菜单", "result main-menu label stays Chinese")
	check(tr("ROGUE_MENU_SETTINGS") == "设置", "menu labels stay Chinese")
	print("Game locale lock: %d failures" % failures)
	quit(1 if failures else 0)

func check(value: bool, message: String) -> void:
	if value: print("PASS: ", message)
	else:
		failures += 1
		push_error(message)
