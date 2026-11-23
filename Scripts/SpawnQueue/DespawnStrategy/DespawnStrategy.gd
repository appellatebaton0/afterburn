@abstract class_name DespawnStrategy extends Resource
## Provides a single method (should_despawn) that decides
## if any given instance should currently despawn.

@abstract func should_despawn(instance :Node2D, distance :float) 
