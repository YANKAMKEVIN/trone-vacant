extends Node
var recorder:Node
var events:Array=[]
func line(step:Dictionary):events.append({"frame":recorder.frames,"dit":step.get("dit",""),"texte":step.get("texte","")})
