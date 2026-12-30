function Id = FigureId(ScriptName)
Name = TransferLearning.FigureScriptName(ScriptName);
Id = regexp(Name, '^FigS?\d+[A-Z]*(?=_|$)', 'match', 'once');
if isempty(Id)
	Id = Name;
end
end