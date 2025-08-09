extends Control

@onready var graph_line = $Line2D
@onready var function_input = $Block_Palette_Example/LineEdit
@onready var update_button = $Button
@onready var input_container = $CanvasLayer/ColorRect2/VBoxContainer
@onready var add_button = $"CanvasLayer/ColorRect2/Add item"
@onready var canvas = $ColorRect
@onready var delete_func = $Block_Palette_Example/Delete

@onready var InputPNG = $InputPNG

var expression = Expression.new()
var graph_width 
var graph_height 
var x_min = -10
var x_max = 10
var y_min = -10
var y_max = 10
var animation_duration = 1.0
var current_time = 0.0
var all_points = []
var current_point_index = 0
var is_animating = false
var points_per_second = 100  # animation speed
var screen_center = Vector2.ZERO
var screen_size: Vector2
var initial_points_per_second = 100
var max_points_per_second = 10000
var acceleration_rate = 1000  # Points per second 
var animation_time = 0.0
var variables = {}

func _ready():
	$CanvasLayer/black_canvas.mouse_filter = MOUSE_FILTER_STOP
	$CanvasLayer/Power_Slot1.visible = true
	$CanvasLayer/black_canvas.color = Color8(0, 0, 0, 174)
	$CanvasLayer/black_canvas.visible = true
	$CanvasLayer/Power_Slot1/Canvas/Hover_detect.gui_input.connect(_on_gui_input)
	$CanvasLayer/ColorRect2.position = Vector2(0, 0)
	$CanvasLayer/Control.position = Vector2(0, -50)
	graph_line.width = 3
	add_button.pressed.connect(_on_add_button_pressed)
	update_button.pressed.connect(_on_update_button_pressed)
	graph_line.points = []
	graph_line.default_color = Color.RED
	update_screen_center()
	get_tree().root.size_changed.connect(_on_window_resized)
	canvas.size = screen_size  # Set the initial size of the canvas
	draw_axes()

	# Add the first LineEdit by default
	_add_line_edit()
	
	$Slot1_position.position = Vector2(462, 259)
	var tween = get_tree().create_tween()
	tween.tween_property($Slot1_position, "position", Vector2(462, 169), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	tween.kill()
	
	add_word_to_graph("H")

func add_word_to_graph(word: String):
	var letter_spacing = 5  # Space between letters
	var current_x_offset = 0
	
	for letter in word:
		match letter.to_upper():
			"H":
				_add_line_edit_with_text("x = " + str(current_x_offset - 2))
				_add_line_edit_with_text("x = " + str(current_x_offset + 2))
				_add_line_edit_with_text("y = 0 for x in [" + str(current_x_offset - 2) + ", " + str(current_x_offset + 2) + "]")
			"A":
				# Define equations for 'A'
				pass
			"P":
				# Define equations for 'P'
				pass
			"Y":
				# Define equations for 'Y'
				pass
			"B":
				# Define equations for 'B'
				pass
			"I":
				# Define equations for 'I'
				pass
			"R":
				# Define equations for 'R'
				pass
			"T":
				# Define equations for 'T'
				pass
			"D":
				# Define equations for 'D'
				pass
			_:
				# Handle spaces or unsupported characters
				pass
		current_x_offset += letter_spacing

func _add_line_edit_with_text(text: String):
	var hbox = HBoxContainer.new()
	var line_edit = LineEdit.new()
	line_edit.text = text
	line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_edit.custom_minimum_size = function_input.size
	line_edit.theme = function_input.theme
	hbox.add_child(line_edit)
	
	var delete_button = Button.new()
	delete_button.text = "X"
	delete_button.custom_minimum_size = delete_func.size
	delete_button.theme = delete_func.theme
	delete_button.pressed.connect(_on_delete_button_pressed.bind(hbox))
	hbox.add_child(delete_button)
	
	input_container.add_child(hbox)
	input_container.move_child(hbox, input_container.get_child_count() - 1)
	
func _process(delta):
	get_node("CanvasLayer/Power_Slot1").position = $Slot1_position.position
	if is_animating:
		animation_time += delta
		points_per_second = min(points_per_second + acceleration_rate * delta, max_points_per_second)
		var points_to_draw = int(animation_time * points_per_second)
		if points_to_draw > all_points.size():
			points_to_draw = all_points.size()
		
		graph_line.clear_points()
		for i in range(points_to_draw):
			graph_line.add_point(all_points[i])
		
		if points_to_draw == all_points.size():
			is_animating = false
			points_per_second = initial_points_per_second  # Reset for next animation

func _on_gui_input(event):
	# Check if the event is a mouse button press
	if event is InputEventMouseButton and event.pressed:
		# Check which mouse button was pressed
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				var tween = get_tree().create_tween()
				var tween2 = get_tree().create_tween()
				$AnimationPlayer.play("slot1_visible_off")
				tween2.tween_property($CanvasLayer/black_canvas, "color:a", 0, 0.4).from(174/255.0)
				tween.tween_property($Slot1_position, "position", Vector2(462, 69), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
				await tween.finished
				$CanvasLayer/black_canvas.mouse_filter = MOUSE_FILTER_IGNORE
				$CanvasLayer/Power_Slot1.visible = false
				tween.kill()

func _on_update_button_pressed():
	print("work")
	update_graph()

func _on_add_button_pressed():
	# Add a new LineEdit when the "plus" button is clicked
	_add_line_edit()

func draw_points():
	graph_line.clear_points()
	for point in all_points:
		graph_line.add_point(point)

func _add_line_edit():
	# Create a new HBoxContainer to hold the LineEdit and delete button
	var hbox = HBoxContainer.new()
	
	# Create a new LineEdit and add it to the HBoxContainer
	var line_edit = LineEdit.new()
	line_edit.placeholder_text = "Enter a function or variable"
	line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_edit.custom_minimum_size = function_input.size
	line_edit.theme = function_input.theme
	hbox.add_child(line_edit)
	
	# Create a delete button and add it to the HBoxContainer
	var delete_button = Button.new()
	delete_button.text = "X"
	delete_button.custom_minimum_size = delete_func.size
	delete_button.theme = delete_func.theme
	delete_button.pressed.connect(_on_delete_button_pressed.bind(hbox))
	hbox.add_child(delete_button)
	
	# Add the HBoxContainer to the input_container
	input_container.add_child(hbox)
	
	# Move the new HBoxContainer to the bottom of the input_container
	input_container.move_child(hbox, input_container.get_child_count() - 1)

	return hbox


func _on_delete_button_pressed(hbox):
	# Remove the HBoxContainer (which contains the LineEdit and delete button)
	input_container.remove_child(hbox)
	hbox.queue_free()

func update_graph():
	# Clear existing variables and graph
	variables.clear()
	all_points.clear()
	graph_line.clear_points()

	# First pass: Process all variable declarations
	for child in input_container.get_children():
		if child is HBoxContainer and child.get_child_count() > 0:
			var line_edit = child.get_child(0)  # The LineEdit is the first child of the HBoxContainer
			if line_edit is LineEdit:
				var input = line_edit.text.strip_edges()
				if input.is_empty():
					continue  # Skip empty inputs
				if input.find("=") != -1 and input.find("y=") != 0 and input.find("r=") != 0:
					# This is a variable declaration
					var parts = input.split("=")
					if parts.size() == 2:
						var var_name = parts[0].strip_edges()
						var var_value = parts[1].strip_edges()
						if var_value.is_valid_float():
							variables[var_name] = float(var_value)
						else:
							print("Invalid variable value: ", input)

	# Second pass: Process functions and graph them
	for child in input_container.get_children():
		if child is HBoxContainer and child.get_child_count() > 0:
			var line_edit = child.get_child(0)  # The LineEdit is the first child of the HBoxContainer
			if line_edit is LineEdit:
				var input = line_edit.text.strip_edges()
				if input.is_empty():
					continue  # Skip empty inputs
				
				var is_explicit = input.find("y=") == 0
				var is_polar = input.find("r=") == 0
				var is_variable = input.find("=") != -1 and !is_explicit and !is_polar

				if is_variable:
					continue  # Skip variable declarations in this pass

				# Substitute variables in the function text
				var function_text = substitute_variables(input)

				# Preprocess the function text (implicit multiplication and exponentiation)
				function_text = preprocess_function_text(function_text)

				# Replace cot(x) with 1/tan(x)
				function_text = function_text.replace("cot(", "1/tan(")

				expression = Expression.new()
				var error

				if is_polar:
					# Handle polar equations (r = ...)
					function_text = function_text.substr(2)  # Remove "r="
					error = expression.parse(function_text, ["t"])
					if error != OK:
						print("Invalid polar function: ", function_text)
						continue
					graph_polar_function()
				elif is_explicit:
					function_text = function_text.substr(2)  # Remove "y="
					# Check if the function is actually implicit (contains 'y' on the right-hand side)
					if function_text.find("y") != -1:
						# Treat as implicit function
						error = expression.parse(function_text, ["x", "y"])
						if error != OK:
							print("Invalid implicit function: ", function_text)
							continue
						graph_implicit_function()
					else:
						# Treat as explicit function
						error = expression.parse(function_text, ["x"])
						if error != OK:
							print("Invalid explicit function: ", function_text)
							continue
						graph_explicit_function()
				else:
					# Treat as implicit function
					error = expression.parse(function_text, ["x", "y"])
					if error != OK:
						print("Invalid implicit function: ", function_text)
						continue
					graph_implicit_function()

	animation_time = 0.0  # Reset animation time when starting a new graph
	is_animating = true if all_points.size() > 0 else false
	draw_points()

func preprocess_function_text(text: String) -> String:
	# Replace implicit multiplication (e.g., 5t -> 5*t)
	var i = 0
	while i < text.length():
		if text[i].is_valid_int() or text[i] == ".":
			var j = i + 1
			while j < text.length() and (text[j].is_valid_int() or text[j] == "."):
				j += 1
			if j < text.length() and text[j].is_valid_identifier():
				text = text.insert(j, "*")
				i = j + 1
			else:
				i = j
		else:
			i += 1
	
	# Replace exponentiation (e.g., x^2 -> x*x)
	var caret_index = text.find("^")
	while caret_index != -1:
		var base_start = caret_index - 1
		while base_start >= 0 and (text[base_start].is_valid_identifier() or text[base_start].is_valid_int() or text[base_start] == "."):
			base_start -= 1
		base_start += 1
		
		var exponent_start = caret_index + 1
		var exponent_end = exponent_start
		while exponent_end < text.length() and (text[exponent_end].is_valid_int() or text[exponent_end] == "."):
			exponent_end += 1
		
		var base = text.substr(base_start, caret_index - base_start)
		var exponent = text.substr(exponent_start, exponent_end - exponent_start)
		var replacement = base
		for k in range(1, exponent.to_int()):
			replacement += "*" + base
		
		text = text.substr(0, base_start) + replacement + text.substr(exponent_end)
		caret_index = text.find("^", base_start + replacement.length())
	
	return text

func substitute_variables(input: String) -> String:
	var result = input
	for var_name in variables:
		result = result.replace(var_name, str(variables[var_name]))
	return result

func graph_explicit_function():
	all_points.clear()
	current_point_index = 0
	points_per_second = initial_points_per_second
	
	for i in range(graph_width):
		var x = lerp(x_min, x_max, float(i) / graph_width)
		var y = expression.execute([x])
		if y == null:
			continue
		if y < y_min or y > y_max:
			continue  # Skip points outside the y-axis range
		var screen_x = remap(x, x_min, x_max, 0, graph_width)
		var screen_y = remap(y, y_max, y_min, 0, graph_height)
		all_points.append(Vector2(screen_x, screen_y))
	
	is_animating = true
	graph_line.clear_points()
	draw_points()

func graph_implicit_function():
	all_points.clear()
	current_point_index = 0
	points_per_second = initial_points_per_second
	
	if expression == null:
		print("Error: Expression is null")
		return
	
	for i in range(graph_width):
		for j in range(graph_height):
			var x = lerp(x_min, x_max, float(i) / graph_width)
			var y = lerp(y_max, y_min, float(j) / graph_height)
			
			var result
			if expression.has_method("execute"):
				result = expression.execute([x, y])
				if expression.has_execute_failed():
					continue
			else:
				return
			
			if result == null:
				# If the result is null, skip this point and continue
				continue
			if typeof(result) != TYPE_FLOAT and typeof(result) != TYPE_INT:
				# If the result is not a number, skip this point and continue
				continue
			if abs(result) < 0.1:
				all_points.append(Vector2(i, j))
	
	is_animating = true
	graph_line.clear_points()
	draw_points()

func graph_polar_function():
	all_points.clear()
	current_point_index = 0
	points_per_second = initial_points_per_second
	
	# Define the range of t (angle in radians)
	var t_min = 0
	var t_max = 2 * PI  # Full circle
	var t_step = 0.01  # Step size for t
	
	var t = t_min
	while t <= t_max:
		var r = expression.execute([t])
		if r == null:
			t += t_step
			continue
		
		# Convert polar to Cartesian coordinates
		var x = r * cos(t)
		var y = r * sin(t)
		
		# Skip points outside the graph bounds
		if x < x_min or x > x_max or y < y_min or y > y_max:
			t += t_step
			continue
		
		# Map to screen coordinates
		var screen_x = remap(x, x_min, x_max, 0, graph_width)
		var screen_y = remap(y, y_max, y_min, 0, graph_height)
		all_points.append(Vector2(screen_x, screen_y))
		
		t += t_step
	
	is_animating = true
	graph_line.clear_points()
	draw_points()
	
func draw_axes():
	# Remove old axes, grid lines, and labels
	for child in get_children():
		if child is Line2D and (child.name == "x_axis" or child.name == "y_axis" or child.name.begins_with("grid")):
			remove_child(child)
			child.queue_free()
		if child is Label and (child.name.begins_with("label_x") or child.name.begins_with("label_y")):
			remove_child(child)
			child.queue_free()
	
	# Create new x and y axes
	var x_axis = Line2D.new()
	var y_axis = Line2D.new()
	x_axis.name = "x_axis"
	y_axis.name = "y_axis"
	x_axis.default_color = Color.WHITE
	x_axis.width = 1
	y_axis.default_color = Color.WHITE
	y_axis.width = 1
	
	var origin_x = remap(0, x_min, x_max, 0, graph_width)
	var origin_y = remap(0, y_min, y_max, graph_height, 0)
	
	x_axis.add_point(Vector2(0, origin_y))
	x_axis.add_point(Vector2(graph_width, origin_y))
	y_axis.add_point(Vector2(origin_x, 0))
	y_axis.add_point(Vector2(origin_x, graph_height))
	
	add_child(x_axis)
	add_child(y_axis)
	
	# Draw grid lines
	var grid_color = Color(1, 1, 1, 0.2)  # Light gray with some transparency
	var grid_width = 1
	
	# Vertical grid lines and x-axis labels
	for i in range(x_min, x_max + 1):
		if i == 0:
			continue  # Skip the y-axis
		var grid_line = Line2D.new()
		grid_line.name = "grid_x_" + str(i)
		grid_line.default_color = grid_color
		grid_line.width = grid_width
		var x = remap(i, x_min, x_max, 0, graph_width)
		grid_line.add_point(Vector2(x, 0))
		grid_line.add_point(Vector2(x, graph_height))
		add_child(grid_line)
		
		# Add x-axis label
		var label = Label.new()
		label.name = "label_x_" + str(i)
		label.text = str(i)
		label.add_theme_font_size_override("font_size", 12)  # Adjust font size
		label.position = Vector2(x - 10, origin_y + 5)  # Position below the x-axis
		add_child(label)
	
	# Horizontal grid lines and y-axis labels
	for i in range(y_min, y_max + 1):
		if i == 0:
			continue  # Skip the x-axis
		var grid_line = Line2D.new()
		grid_line.name = "grid_y_" + str(i)
		grid_line.default_color = grid_color
		grid_line.width = grid_width
		var y = remap(i, y_min, y_max, graph_height, 0)
		grid_line.add_point(Vector2(0, y))
		grid_line.add_point(Vector2(graph_width, y))
		add_child(grid_line)
		
		# Add y-axis label
		var label = Label.new()
		label.name = "label_y_" + str(i)
		label.text = str(i)
		label.add_theme_font_size_override("font_size", 12)  # Adjust font size
		label.position = Vector2(origin_x + 5, y - 10)  # Position to the left of the y-axis
		add_child(label)

func update_screen_center():
	screen_size = get_viewport_rect().size
	screen_center = screen_size / 2
	graph_width = int(screen_size.x)
	graph_height = int(screen_size.y)

func _on_window_resized():
	# Update positions of all HBoxContainers
	for child in input_container.get_children():
		if child is HBoxContainer:
			child.position = Vector2(0, child.get_index() * child.size.y)
	var old_width = graph_width
	var old_height = graph_height
	update_screen_center()
	
	# Rescale all_points
	for i in range(all_points.size()):
		all_points[i].x = (all_points[i].x / old_width) * graph_width
		all_points[i].y = (all_points[i].y / old_height) * graph_height
	
	# Rescale graph_line points
	for i in range(graph_line.get_point_count()):
		var point = graph_line.get_point_position(i)
		point.x = (point.x / old_width) * graph_width
		point.y = (point.y / old_height) * graph_height
		graph_line.set_point_position(i, point)
	
	update_canvas_size()
	draw_axes()
	update_graph_line_position()  

func update_graph_line_position():
	for i in range(graph_line.get_point_count()):
		var point = graph_line.get_point_position(i)
		point = Vector2(
			remap(point.x, 0, graph_width, 0, screen_size.x),
			remap(point.y, 0, graph_height, 0, screen_size.y)
		)
		graph_line.set_point_position(i, point)

func remap(value, in_min, in_max, out_min, out_max):
	return (value - in_min) * (out_max - out_min) / (in_max - in_min) + out_min

func update_canvas_size():
	canvas.size = screen_size

func _on_hide_list_pressed() -> void:
	$AnimationPlayer.play("Hide")
	
func _on_show_list_pressed() -> void:
	$AnimationPlayer.play("show")

func _on_hover_detect_mouse_entered() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property($CanvasLayer/Power_Slot1, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_hover_detect_mouse_exited() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property($CanvasLayer/Power_Slot1, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
