extends RichTextLabel
func _ready() -> void:
	var keys = Main.leaderboard.keys()
	keys.sort_custom(func(a, b): return Main.leaderboard[a] > Main.leaderboard[b])
	var last_rank := 1
	var last_amount := -1
	var txt = "[font_size=48]"
	for i in min(len(keys), 10):
		var rank: int = i + 1
		var amount: int = Main.leaderboard[keys[i]]
		var user := await Main.get_user(keys[i])
		if amount == last_amount: rank = last_rank
		else: 
			last_amount = amount
			last_rank = rank
		txt += "{rank}. {name}: {amount}\n".format({
			"rank": rank,
			"name": user.display_name,
			"amount": amount
		})
	text = txt
