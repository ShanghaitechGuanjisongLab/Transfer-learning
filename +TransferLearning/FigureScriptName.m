function Name = FigureScriptName(ScriptName)
[~, Name] = fileparts(char(ScriptName));
if ~isempty(Name) && ~startsWith(Name, 'LiveEditorEvaluationHelper')
	return;
end
ActiveFile = matlab.desktop.editor.getActiveFilename();
[Folder, Name, Extension] = fileparts(char(ActiveFile));
FigureFolder = TransferLearning.ProjectPath('英文图');
assert(isfile(ActiveFile) && any(strcmpi(Extension, {'.m', '.mlx'})) && startsWith([Folder filesep], [FigureFolder filesep], IgnoreCase=ispc) && ~startsWith(Name, 'LiveEditorEvaluationHelper'), 'TransferLearning:UnknownFigureScript', '无法确定图号，请在 MATLAB 编辑器中激活已保存的英文图脚本，或使用 F5 运行完整脚本。');
end