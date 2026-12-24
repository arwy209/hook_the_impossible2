extends SceneTree
func _initialize():
	var out=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	out.store_line(Engine.get_license_text())
	for part in Engine.get_copyright_info():
		out.store_line(str(part))
	var terms=Engine.get_license_info()
	for key in terms:
		out.store_line(key)
		out.store_line(terms[key])
	out.close()
	quit()