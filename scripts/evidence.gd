class_name Evidence
extends Resource

@export var statement_text: String = ""
@export var evidence_tag: String = ""   # matched against Suspect.crime_tag
@export var is_matched: bool = false    # true = real evidence; false = fabricated/mismatched fodder
