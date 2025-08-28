extends Panel



func _ready() -> void:
	connect_signals()
	Portfolio.get_portfolio_summary()
	
	
func connect_signals() -> void:
	var _1: int = Portfolio.get_portfolio_complete.connect(_on_get_portfolio_complete)


func _on_get_portfolio_complete(portfolio: Dictionary) -> void:
	if portfolio.has("error"):
		%FarmPlotsOwned.text = "0"
		return
	var count: int = portfolio.farmPlotNFTCount
	%FarmPlotsOwned.text = str(count)
