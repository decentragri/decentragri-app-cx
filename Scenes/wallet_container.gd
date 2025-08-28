extends VBoxContainer



func _ready() -> void:
	connect_signals()
	Wallet.get_user_balances()
	
func connect_signals() -> void:
	var _1: int = Wallet.balances_fetched.connect(_on_get_user_balances_completed)
	

func _on_visibility_changed() -> void:
	if visible:
		Wallet.get_user_balances()


func _on_get_user_balances_completed(balances: Dictionary) -> void:
	set_wallet_portfolio_value(balances)
	


func set_wallet_portfolio_value(balances: Dictionary) -> void:
	var native_balance: String = str(balances.native.balance)
	var native_value_usd: float = balances.native.valueUSD
	
	var dagri_balance: String = str(balances.dagri.balance)
	var dagri_value_usd: float = balances.dagri.valueUSD
	
	var portfolio_value: float = native_value_usd + dagri_value_usd

	# Trim to max 8 decimals (no rounding)
	native_balance = _format_balance(native_balance)
	dagri_balance = _format_balance(dagri_balance)
	
	%PortfolioValue.text = "$" + str(portfolio_value)
	%TokenBalances.text = "(" + native_balance + " ETH + " + dagri_balance + " DAGRI)"
	
	%PieChart.elements.ETH = native_value_usd
	%PieChart.elements.DAGRI = dagri_value_usd
	%PieChart.queue_redraw()
	
	
func _format_balance(balance: String) -> String:
	if balance.find(".") == -1:
		return balance
	var parts: Array = balance.split(".")
	var integer_part: String = str(parts[0])
	var frac_part: String = str(parts[1])
	if frac_part.length() > 8:
		frac_part = frac_part.substr(0, 8)  # length is int, so no type error
	return integer_part + "." + frac_part
	

	
	
	
