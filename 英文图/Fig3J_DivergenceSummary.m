% Fig3J: conceptual summary of divergence during learning and transfer.
% Reconstructed from the retained Fig3J SVG geometry on 2026-12-19.

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end

CanvasMm = [120 58];
UnitsPerMm = 10;
LabelSize = 6 * 25.4 / 72 * UnitsPerMm;
UpperColor = '#086D62';
DeepColor = '#586978';
LearnedX = 285;
TransferX = 850;
ArrowY = [420 170];
ArrowEnds = [363 772];
UpperY = 170;
DeepY = 420;
DotRadius = 5.2;
TrialOffsets = [-56 -18; -48 12; -38 -35; -30 28; -17 -8; -6 40; ...
	8 -30; 18 18; 32 -8; 45 30; 55 -20; 63 6];
TransferOffsets = TrialOffsets .* 0.62;
LearnedAudioOffsets = TrialOffsets .* 0.30;

Lines = [
	"<?xml version=""1.0"" encoding=""UTF-8""?>"
	sprintf(['<svg xmlns="http://www.w3.org/2000/svg" width="%gmm" height="%gmm" viewBox="0 0 %g %g" ' ...
		'role="img" aria-labelledby="fig3j-title fig3j-desc">'], CanvasMm, CanvasMm * UnitsPerMm)
	"<title id=""fig3j-title"">Divergence during learning and cross-modal transfer</title>"
	"<desc id=""fig3j-desc"">Conceptual point clouds show high divergence in naive light-water and audio-water states, lower divergence after audio-water learning, and intermediate divergence during light-water transfer.</desc>"
	sprintf(['<style>text{font-family:Arial,Helvetica,sans-serif;font-size:%.8fpx;fill:#26343A}' ...
		'.strong{font-weight:700}.row{font-weight:700}.muted{fill:#526267}.center{text-anchor:middle}</style>'], LabelSize)
	"<defs>"
	"<marker id=""fig3j-arrow"" markerUnits=""userSpaceOnUse"" markerWidth=""13"" markerHeight=""13"" refX=""12"" refY=""6.5"" orient=""auto""><path d=""M0 0 L13 6.5 L0 13 Z"" fill=""#526267""/></marker>"
	"</defs>"
	"<path d=""M155 290 H1140"" stroke=""#D6DDDC"" stroke-width=""2""/>"
	iLabel(285, 47, 'strong center', 'Naive')
	iLabel(850, 47, 'strong center', 'Transfer')
	iLabel(850, 560, 'strong center', 'Learned')
	iLabel(52, 177, 'row', 'Light-water')
	iLabel(52, 427, 'row', 'Audio-water')
	iCloud('fig3j-naive-light', [LearnedX UpperY], TrialOffsets, DotRadius, '#F38BA8')
	iCloud('fig3j-transfer-light', [TransferX UpperY], TransferOffsets, DotRadius, '#FAB387')
	iCloud('fig3j-naive-audio', [LearnedX DeepY], TrialOffsets, DotRadius, '#89DCEB')
	iCloud('fig3j-learned-audio', [TransferX DeepY], LearnedAudioOffsets, DotRadius, '#A6E3A1')
	iLabel(285, 275, 'muted center', 'High divergence')
	iLabel(850, 258, 'muted center', 'Intermediate divergence')
	iLabel(285, 525, 'muted center', 'High divergence')
	iLabel(850, 492, 'muted center', 'Low divergence')
	iArrow(ArrowEnds, ArrowY(1))
	iArrow(ArrowEnds, ArrowY(2))
	"</svg>"
];

SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig3J_DivergenceSummary.svg');
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, 'Unable to write the Fig3J SVG: %s', SvgPath);
FileCleanup = onCleanup(@() fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
fprintf('Wrote: %s\n', SvgPath);

function Line = iLabel(X, Y, Class, Label)
Line = string(sprintf('<text x="%.10g" y="%.10g" class="%s">%s</text>', X, Y, Class, Label));
end

function Line = iArrow(Endpoints, Y)
Line = string(sprintf(['<path d="M%g %.10g H%g" fill="none" stroke="#526267" stroke-width="3" ' ...
	' marker-end="url(#fig3j-arrow)"/>'], Endpoints(1), Y, Endpoints(2)));
end

function Lines = iCloud(Id, Center, Offsets, DotRadius, Color)
Lines = strings(size(Offsets, 1) + 2, 1);
Lines(1) = sprintf('<g id="%s" transform="translate(%.10g %.10g)" fill="%s" stroke="#FFFFFF" stroke-width="1.3">', ...
	Id, Center(1), Center(2), Color);
for TrialIndex = 1:size(Offsets, 1)
	Lines(TrialIndex + 1) = sprintf('<circle cx="%g" cy="%g" r="%g"/>', Offsets(TrialIndex, :), DotRadius);
end
Lines(end) = '</g>';
end