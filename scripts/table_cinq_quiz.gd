class_name TableCinqQuiz
## Genere les questions de la table de 5.
## Pour chaque multiplication 5 x n, on tire la bonne reponse et 3 faux resultat
## plausibles, places dans les 4 voies dans un ordre aleatoire.

static func build() -> Array:
	var quiz: Array = []
	var last_correct_lane := -1
	for n in range(1, 11):
		var correct := 5 * n
		var wrongs := _wrong_answers(n, correct)
		var labels: Array = [str(correct)]
		for w in wrongs:
			labels.append(str(w))
		labels.shuffle()
		var correct_lane := labels.find(str(correct))
		# La bonne reponse ne doit jamais etre sur la meme voie que la precedente.
		if correct_lane == last_correct_lane:
			var other := (correct_lane + 1 + randi() % 3) % 4
			var tmp = labels[correct_lane]
			labels[correct_lane] = labels[other]
			labels[other] = tmp
			correct_lane = other
		last_correct_lane = correct_lane
		var lanes: Array = []
		for lane in range(4):
			lanes.append({
				"label": labels[lane],
				"correct": lane == correct_lane,
			})
		quiz.append({"n": n, "correct": correct, "lanes": lanes})
	return quiz


static func _wrong_answers(n: int, correct: int) -> Array:
	var candidates := [
		5 + n, 4 * n, 6 * n, 5 * n + 5, 5 * n - 5,
		n * n, 50 - n, 5 * n + n, 3 * n, 5 + 5 * n,
	]
	var wrongs: Array = []
	for c in candidates:
		if c > 0 and c != correct and not wrongs.has(c):
			wrongs.append(c)
	wrongs.shuffle()
	return wrongs.slice(0, 3)
