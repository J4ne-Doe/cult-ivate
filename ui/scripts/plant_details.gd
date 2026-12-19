extends Control

@export var ui_name : Label
@export var ui_desc : RichTextLabel
@export var ui_icon : TextureRect 
@export var ui_current_rate : Label
@export var ui_current_value : Label

@onready var current_details = $VBoxContainer/CurrentDetails

func update_plant(n, desc, icon):
	ui_name.text = n
	ui_desc.text = desc
	ui_icon.texture = icon
