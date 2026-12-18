class_name CodexPicture
extends TextureRect
## Shows a texture centred in this box at the largest whole-number scale that fits
## (so pixels stay square); bigger art is shrunk to fit. Unknown = dark silhouette.

@export var silhouette_color: Color = Color(0.08, 0.06, 0.05, 1.0)


func show_texture(art: Texture2D, known: bool) -> void:
	modulate = Color.WHITE if known else silhouette_color
	texture = art
	if art == null:
		return
	var box := (get_parent() as Control).size
	var fit: float = minf(box.x / art.get_width(), box.y / art.get_height())
	var zoom: float = floorf(fit) if fit >= 1.0 else fit
	texture_filter = TEXTURE_FILTER_PARENT_NODE if fit >= 1.0 else TEXTURE_FILTER_LINEAR
	size = (art.get_size() * zoom).floor()
	position = ((box - size) * 0.5).floor()
