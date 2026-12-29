extends "res://tests/greetings.gd"
var invited:=-1

func action(choice:=0):
	if s.current()[1]!="invite" or s.state.team.size()!=1:
		await super.action(choice)
		if invited>=0 and s.state.step==8:
			await walk(Vector2(-12,-10))
			await walk(Vector2(-21,-7))
		return
	await walk()
	await wait_frames(2)
	print("GUIDE ",g.greetings.candidate," ",w.player.position," team ",s.state.team)
	assert(g.greetings.candidate==1)
	send(KEY_G)
	await wait_frames(9)
	await ask_for_tip()
	send(KEY_1)
	await wait_frames(2)
	invited=g.tips.target
	print("INVITEE ",invited," at ",w.npcs[invited].node.position)
	assert(invited==4 and s.state.team==[0])
	await walk(Vector2(-12,-10))
	await approach_neighbor(invited)
	assert(g.nearest().get("index")==invited and g.tips.target==invited)
	send(KEY_E)
	assert(g.conversation.speaker==w.npcs[invited].node)
	send(KEY_1)
	await wait_frames(4)
	assert(g.tips.target<0 and s.state.team==[0,invited])
	var saved=Saves.restore()
	assert(saved.summer.team.size()==2 and saved.summer.team[1]==invited)
	send(KEY_ESCAPE)
	await wait_frames(3)
	print("TEAM TIP JOIN PASS ",s.state.team)

func run():
	await first_contact()
	send(KEY_ESCAPE)
	w._select(2)
	w._start_play()
	await restart()
	assert(w.selected==2 and s.state.seen.size()==1)
	await assemble_club()
	assert(s.state.team==[0,invited,1] and s.state.step==8)
	await restart()
	assert(s.state.team==[0,invited,1] and s.state.step==8)
	assert(g.greetings.score(s,2,1)==1 and s.state.club==255 and s.state.ledger.size()==1)
	for value in s.state.wallet:assert(value==100)
	print("TEAM TIP PASS ",s.state.team)
	quit()
