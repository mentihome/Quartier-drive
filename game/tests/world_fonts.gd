extends "res://tests/chapter_one.gd"
# Reproduce Web font availability in a standalone test process. Never rely
# on fonts from the runner to resolve a missing 3D glyph.
const Signs=preload("res://fonts/DejaVuSans.ttf")

func run():
	var builtin=ThemeDB.fallback_font
	if builtin is FontFile:builtin.allow_system_fallback=false
	assert(not Signs.allow_system_fallback)
	for ch in "ÄäÖöÜüß«»→★◆⌂•…":
		assert(Signs.has_char(ch.unicode_at(0)))
	await start()
	s.film.finish()
	g._update_objective_marker()
	var marks:={"⌂":0,"★":0,"◆":0}
	var ts=TextServerManager.get_primary_interface()
	for label in w.find_children("*","Label3D",true,false):
		for symbol in marks:
			if symbol not in label.text:continue
			marks[symbol]+=label.text.count(symbol)
			assert(label.font==Signs)
			var line:=TextLine.new()
			assert(line.add_string(label.text,label.font,label.font_size))
			for glyph in ts.shaped_text_get_glyphs(line.get_rid()):
				assert(glyph.font_rid.is_valid() and glyph.index!=0,label.text)
	assert(marks=={"⌂":4,"★":4,"◆":1})
	g._open_dialog("Abzeichen","Form", [["★ Stern",g.close_dialog],["◆ Raute",g.close_dialog]])
	for i in [2,3]:assert(g.dialog_box.get_child(i).get_theme_font("font")==Signs)
	g.close_dialog()
	print("WORLD FONTS PASS ",marks)
	w.queue_free()
	await process_frame
	quit()
