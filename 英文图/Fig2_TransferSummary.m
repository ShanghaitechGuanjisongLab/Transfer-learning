ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

CanvasMm = [105 40];
UnitsPerMm = 10;
LabelSize = 6*25.4/72*UnitsPerMm;
Teal = '#156E61';
Muted = '#526267';

MidX = CanvasMm(1)*UnitsPerMm/2;
LearnedX = 175;
TransferX = 2*MidX - LearnedX;
PairY = 111;
BandY = 268;

Lines = [
	"<?xml version=""1.0"" encoding=""UTF-8""?>"
	sprintf(['<svg xmlns="http://www.w3.org/2000/svg" width="%gmm" height="%gmm" viewBox="0 0 %g %g" ' ...
		'role="img" aria-labelledby="transfer-title transfer-desc">'], CanvasMm, CanvasMm*UnitsPerMm)
	"<title id=""transfer-title"">Persistence of low divergence across a cue switch</title>"
	"<desc id=""transfer-desc"">Proposed model. The auditory cue is replaced by light after 12 hours, while the water reward stays the same. Low trial-to-trial divergence after learning persists into the first transfer block and may reflect memory of the learned task. The band links the two stages conceptually.</desc>"
	sprintf(['<style>text{font-family:Arial,Helvetica,sans-serif;font-size:%.8fpx;fill:#26343A}' ...
		'.strong{font-weight:700}.teal{fill:%s}.muted{fill:%s}.center{text-anchor:middle}</style>'], ...
		LabelSize, Teal, Muted)
	sprintf('<g id="transfer-learned" transform="translate(%g %g)">', LearnedX, PairY)
	iLabel(0, -73, 'strong center', 'Learned')
	"<g id=""audio-cue"" transform=""translate(-66 0)"" stroke=""#286880"" stroke-width=""4"" stroke-linejoin=""round"" stroke-linecap=""round"">"
	"<path d=""M-35 -13 H-20 L4 -32 V32 L-20 13 H-35 Z"" fill=""#A9DFEC""/>"
	"<path d=""M-20 -13 V13 M15 -10 Q24 0 15 10 M25 -20 Q43 0 25 20 M35 -30 Q62 0 35 30"" fill=""none""/>"
	"</g>"
	iWaterReward()
	iLabel(0, 80, 'muted center', 'Audio&#8211;water')
	"</g>"
	sprintf('<g id="cue-switch" transform="translate(%g %g)">', MidX, PairY)
	iLabel(0, -21, 'strong center', 'Cue switch')
	"<path d=""M-160 0 H148"" stroke=""#526267"" stroke-width=""3""/>"
	"<path d=""M162 0 L146 -7 V7 Z"" fill=""#526267""/>"
	iLabel(0, 38, 'muted center', '12 h')
	"</g>"
	sprintf('<g id="transfer-first-block" transform="translate(%g %g)">', TransferX, PairY)
	iLabel(0, -73, 'strong center', 'Transfer')
	"<g id=""light-cue"" transform=""translate(-66 0)"" stroke=""#9F6818"" stroke-width=""3.8"" stroke-linecap=""round"" stroke-linejoin=""round"">"
	"<path d=""M-11 20 C-11 10 -24 6 -24 -9 A24 24 0 1 1 24 -9 C24 6 11 10 11 20 Z"" fill=""#F9E2AF""/>"
	"<path d=""M-10 27 H10 M-7 34 H7 M-38 -9 H-32 M32 -9 H38 M-28 -35 L-23 -30 M23 -30 L28 -35 M0 -47 V-41 M-7 -6 L0 1 L7 -6 M0 1 V20"" fill=""none""/>"
	"</g>"
	iWaterReward()
	iLabel(0, 80, 'muted center', 'Light&#8211;water, block 1')
	"</g>"
	sprintf('<g id="transfer-maintained" transform="translate(0 %g)">', BandY)
	sprintf('<path d="M%g 0 H%g" stroke="#DBEEE8" stroke-width="54" stroke-linecap="round"/>', LearnedX, TransferX)
	sprintf('<path d="M%g -58 V-10 M%g -58 V-10" stroke="%s" stroke-width="2.5"/>', LearnedX, TransferX, Teal)
	sprintf('<circle cx="%g" r="9" fill="white" stroke="%s" stroke-width="3.3"/>', LearnedX, Teal)
	sprintf('<circle cx="%g" r="9" fill="white" stroke="%s" stroke-width="3.3"/>', TransferX, Teal)
	iLabel(MidX, 7, 'strong teal center', 'Low trial-to-trial divergence persists')
	sprintf('<path d="M%g 27 V57" stroke="%s" stroke-width="2.4" stroke-dasharray="5 5"/>', MidX, Teal)
	iLabel(MidX, 89, 'center', 'A possible signature of memory')
	"</g>"
	"</svg>"
];

SvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_TransferSummary.svg']);
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, 'Unable to write the transfer summary SVG: %s', SvgPath);
FileCleanup = onCleanup(@()fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
fprintf('Wrote: %s\n', SvgPath);

function Line = iLabel(X, Y, Class, Label)
Line = string(sprintf('<text x="%g" y="%g" class="%s">%s</text>', X, Y, Class, Label));
end

function Lines = iWaterReward()
Lines = [
	"<g class=""water-reward"">"
	"<path d=""M-2 0 H34"" stroke=""#526267"" stroke-width=""2.8""/>"
	"<path d=""M44 0 L32 -6 V6 Z"" fill=""#526267""/>"
	"<path d=""M79 -32 C74 -20 57 -4 57 10 A22 22 0 0 0 101 10 C101 -4 84 -20 79 -32 Z"" fill=""#A7D0F5"" stroke=""#316998"" stroke-width=""3.6"" stroke-linejoin=""round""/>"
	"<path d=""M65 8 Q64 18 74 22"" fill=""none"" stroke=""white"" stroke-width=""4"" stroke-linecap=""round""/>"
	"</g>"
];
end