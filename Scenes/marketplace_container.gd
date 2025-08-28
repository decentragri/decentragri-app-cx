extends VBoxContainer

var for_sale_slot: PackedScene = preload("res://ScenesComponents/for_sale_slot.tscn")


func _ready() -> void:
	connect_signals()
	
	
func connect_signals() ->void:
	var _1: int = Marketplace.get_valid_farm_plots_complete.connect(_on_get_valid_farm_plots_complete)
	


func _on_get_valid_farm_plots_complete(farm_plots: Array) -> void:
	clear_container()
	for farm_plot: Dictionary in farm_plots:
		var slot_for_sale: Control = for_sale_slot.instantiate()
		%ForSaleContainer.add_child(slot_for_sale)

		slot_for_sale.slot_data(farm_plot)
		


func _on_visibility_changed() -> void:
	if visible:
		Marketplace.get_valid_farm_plots()


func clear_container() -> void:
	for child: Control in %ForSaleContainer.get_children():
		child.queue_free()
	
