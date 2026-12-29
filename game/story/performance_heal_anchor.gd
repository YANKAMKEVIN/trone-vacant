extends Node3D
## Suivre la pose publiée, même si la prise est déjà passée ou en mouvements réduits.
var follow: Callable

func bind(skeleton: Skeleton3D, anchor: Callable) -> void:
 follow=anchor
 skeleton.skeleton_updated.connect(_sync)

func _sync() -> void:
 if not follow.is_valid() or not is_inside_tree():return
 var point: Vector3=follow.call()
 if not point.is_finite():return
 global_position=point
 var eye:=get_viewport().get_camera_3d()
 if eye!=null and global_position.distance_to(eye.global_position)>.05:look_at(eye.global_position)
