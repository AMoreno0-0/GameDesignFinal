extends CanvasLayer

var info:ShopInfo
var inventory:Array[String]
var selection:String
var curr_shop:ShopInfo
var slot_items:Array[Item] = []
var slots:Array[Button] = []
var selected_index:int = -1
var page:int = 0
var selling:bool = false
var sell_items:Array[Item] = []
var next_button:Button
var status:Label

func _ready() -> void:
	# Both layers retain this script; only BuySell controls transactions.
	if name != "BuySell":
		return
	if LocationHandler.location == "butcher" or get_parent().name == "ButcherInterior":
		curr_shop = ButcherInfo.new()
	elif LocationHandler.location == "generalstore" or get_parent().name == "GeneralStoreInterior":
		curr_shop = GSInfo.new()
	else:
		return
	for child in get_children():
		if child is Button:
			child.pressed.connect(_on_button_pressed.bind(String(child.name)))
	var merchandise:Array[Item] = curr_shop.possible_inventory
	# Animals have zero prices; offer raw meat without changing ButcherInfo.
	if curr_shop is ButcherInfo:
		merchandise = [Meat.new("raw", 1, false), Meat.new("raw", 2, false)]
	for child in get_parent().get_node("ColorRect/Inventory").get_children():
		if child is Button:
			var rand_item:int = randi_range(0, merchandise.size() - 1)
			var item:Item = merchandise[rand_item]
			inventory.append(item.name)
			slot_items.append(item)
			slots.append(child)
			child.add_theme_font_size_override("font_size", 20)
			child.toggle_mode = true
			child.pressed.connect(_select_slot.bind(slots.size() - 1))
	status = Label.new()
	status.position = Vector2(35, 480)
	add_child(status)
	next_button = Button.new()
	next_button.text = "Next page"
	next_button.position = Vector2(650, 480)
	add_child(next_button)
	next_button.pressed.connect(_next_page)
	PlayerInventory.inventory_updated.connect(_inventory_changed)
	_refresh()

func _select_slot(index:int) -> void:
	selected_index = index
	var items:Array[Item] = sell_items if selling else slot_items
	selection = items[page * slots.size() + index].name
	_refresh()

func _refresh() -> void:
	sell_items.clear()
	for key in PlayerInventory.inventory:
		var entry:Array = PlayerInventory.inventory[key]
		var item:Item = entry[0]
		if entry[1] > 0 and item.price > 0 and ((curr_shop is ButcherInfo and item is Meat) or (curr_shop is GSInfo and item is Preservative)):
			sell_items.append(item)
	var items:Array[Item] = sell_items if selling else slot_items
	if page * slots.size() >= items.size():
		page = 0
		selected_index = -1
	for i in range(slots.size()):
		var index:int = page * slots.size() + i
		var slot:Button = slots[i]
		slot.disabled = index >= items.size()
		slot.set_pressed_no_signal(i == selected_index and not slot.disabled)
		if slot.disabled:
			slot.text = "Empty"
		else:
			var item:Item = items[index]
			var title:String = item.name.capitalize()
			if item is Meat:
				title += " (Large)" if item.size == 2 else " (Small)"
			slot.text = "%s: %d gold" % [title, item.price]
	next_button.visible = items.size() > slots.size()
	status.text = ("Select owned item, then Sell" if selling else "Select merchandise, then Buy") + " | Gold: " + str(PlayerInventory.inventory["gold"][1])

func _next_page() -> void:
	page += 1
	selected_index = -1
	selection = ""
	_refresh()

func _inventory_changed(_item_name:String, _count:int) -> void:
	selected_index = -1
	selection = ""
	_refresh()

func _on_button_pressed(button_name:String) -> void:
	var wants_sell:bool = button_name == "SellButton"
	if wants_sell != selling:
		selling = wants_sell
		page = 0
		selected_index = -1
		selection = ""
		_refresh()
		return
	if selected_index < 0:
		return
	var items:Array[Item] = sell_items if selling else slot_items
	var index:int = page * slots.size() + selected_index
	if index >= items.size():
		return
	var item:Item = items[index]
	if selling:
		if PlayerInventory._sell_item(item):
			TownValues.update_trust(1)
			status.text = "Sold " + item.name
	else:
		# New object for each purchase, especially for meat timers.
		var purchased:Item
		if item is Meat:
			purchased = Meat.new(item.name, item.size, item.hunted)
		else:
			purchased = Preservative.new(item.name, item.price)
		if PlayerInventory._buy_item(purchased):
			status.text = "Bought " + item.name
		else:
			status.text = "Not enough gold"
