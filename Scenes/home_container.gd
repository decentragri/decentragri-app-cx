extends VBoxContainer



func _ready() -> void:
	set_greetings_label() 

	
func set_greetings_label() -> void:
	var greetings: Array[String] = [
		"Hope your crops are thriving!",
		"Let's grow something amazing today!",
		"Sunshine and success to you!",
		"Plant good seeds, reap great harvests!",
		"The soil is calling — time to shine!",
		"Let the earth reward your hard work!",
		"A perfect day for smart farming!",
		"Nature’s ready — are you?",
		"May your yields be plentiful!",
		"Let’s turn dirt into gold!"
	]
	var random_greeting: String = greetings[randi() % greetings.size()]
	%GreetingsLabel.text = "Hello " + "0x..." + get_last_4_chars(User.username) +"!"
	%GreetingQuote.text = random_greeting


func get_last_4_chars(input_str: String) -> String:
	if input_str.length() <= 4:
		return input_str
	return input_str.substr(input_str.length() - 4, 4)
