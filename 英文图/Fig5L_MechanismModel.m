ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

Teal = [21 110 97];
Plum = [102 76 141];
TealHex = iHex(Teal);
PlumHex = iHex(Plum);
Outline = 'M49 78 C142 42 293 38 406 72 L382 301 C279 272 148 283 72 318 Z';
CanvasMm = [87.643768 39.430836];
CanvasUnits = [876.43769 394.30835];
LabelSize = (6*25.4/72) * CanvasUnits(1)/CanvasMm(1);

Lines = [
	"<?xml version=""1.0"" encoding=""UTF-8""?>"
	sprintf(['<svg xmlns="http://www.w3.org/2000/svg" width="%.10gmm" height="%.10gmm" viewBox="0 0 %.10g %.10g" ' ...
		'role="img" aria-labelledby="m1-title m1-desc">'], CanvasMm(1), CanvasMm(2), CanvasUnits(1), CanvasUnits(2))
	"<title id=""m1-title"">Layer-specific mechanisms of transfer in MOp</title>"
	"<desc id=""m1-desc"">Proposed model. A decrease in trial-to-trial divergence in layers 2/3 stabilizes a learned population trace. The trace is reactivated in the 12 h transfer cohort and weaker in the 7 d cohort. Thalamic projections to layer 5 support higher response heterogeneity and faster learning.</desc>"
	sprintf(['<style>text{font-family:Arial,Helvetica,sans-serif;font-size:%.8fpx;fill:#26343A}' ...
		'.title{font-size:28px;font-weight:700}.heading,.phase{font-weight:700}.muted{fill:#526267}' ...
		'.teal{fill:%s}.plum{fill:%s}.center{text-anchor:middle}</style>'], LabelSize, TealHex, PlumHex)
	"<defs>"
	sprintf('<clipPath id="m1-tissue"><path d="%s"/></clipPath>', Outline)
	iMarker('m1-arrow-ink', '#526267')
	iMarker('m1-arrow-teal', TealHex)
	iMarker('m1-arrow-plum', PlumHex)
	"</defs>"
];

Lines = [Lines;
	"<g id=""m1-cortical-section"" transform=""translate(-28.982422 10.039863)"">"
	iLabel(32, 35, 'title', 'MOp')
	"<g clip-path=""url(#m1-tissue)"">"
	"<rect x=""40"" y=""38"" width=""378"" height=""282"" fill=""#F1EEEA""/>"
	"<path d=""M37 110 C142 72 286 61 414 100 L407 160 C287 130 153 140 48 180 Z"" fill=""#DBEEE8""/>"
	"<path d=""M57 218 C159 178 286 173 407 203 L397 267 C279 235 157 251 63 286 Z"" fill=""#E9E1F1""/>"
	"<path d=""M49 106 C151 70 276 64 410 99 M54 178 C153 141 288 130 399 160 M59 218 C159 179 286 173 397 201 M64 285 C157 251 279 236 388 266"" fill=""none"" stroke=""#FFFFFF"" stroke-width=""2.5""/>"
	iLabel(81, 142, 'phase teal', 'Layers 2/3')
	iLabel(94, 251, 'phase plum', 'Layer 5')
	"</g>"
	sprintf('<path d="%s" fill="none" stroke="#77817F" stroke-width="2.8"/>', Outline)
	"<path d=""M174 354 C176 336 212 323 255 324 C299 321 333 334 342 350 C346 368 312 383 263 383 C221 384 179 374 174 354 Z"" fill=""#E9E1F1"" stroke=""#A696B7"" stroke-width=""2.4""/>"
	iLabel(259, 371, 'phase plum center', 'Thalamus')
];
UpperCells = [200 126 .75; 251 119 .93; 305 116 .85; 352 122 .72];
DeepCells = [190 241 .46; 237 231 .86; 281 227 .57; 352 238 .99];
ThalamicCells = [241 341; 277 341; 311 345];
ProjectionTargets = DeepCells(2:4, 1:2);
FiberBends = [10 -12 16];
FiberRotations = [0 0 0; 21.399952 291.99665 327.41836; 0 0 0];
FiberColor = iHex(255 - (255 - Plum)*0.79);
Lines(end+1, 1) = "<g id=""m1-thalamic-projections"">";
for FiberIndex = 1:size(ThalamicCells, 1)
	Lines(end+1, 1) = iProjection(ThalamicCells(FiberIndex, :), ProjectionTargets(FiberIndex, :), ...
		FiberBends(FiberIndex), FiberRotations(FiberIndex, :), FiberColor);
end
Lines(end+1, 1) = "</g>";
Lines(end+1, 1) = "<g clip-path=""url(#m1-tissue)"">";
for CellIndex = 1:size(UpperCells, 1)
	Lines(end+1, 1) = iNeuron(UpperCells(CellIndex, :), Teal);
	Lines(end+1, 1) = iNeuron(DeepCells(CellIndex, :), Plum);
end
Lines = [Lines;
	iNeuron([315.01117 224.89525 .86], Plum)
	"</g>"
	sprintf('<path d="M402 124 H438" fill="none" stroke="%s" stroke-width="3" marker-end="url(#m1-arrow-teal)"/>', TealHex)
	sprintf('<path d="M389 239 H438" fill="none" stroke="%s" stroke-width="3" marker-end="url(#m1-arrow-plum)"/>', PlumHex)
	"</g>"
];

Lines = [Lines;
	"<g id=""m1-population-memory"">"
	iLabel(225.99167, 19.288574, 'phase center', 'After learning')
	iLabel(216.54227, 44.288582, 'muted center', 'Memory trace formed')
	"<path d=""M223.01328 51.882447 v40.08483"" fill=""none"" stroke=""#526267"" stroke-width=""2.16147"" marker-end=""url(#m1-arrow-ink)""/>"
	iLabel(422.21826, 117.99012, 'heading teal', 'Decrease in')
	iLabel(422.21826, 145.99011, 'heading teal', 'divergence')
	iLabel(422.21826, 171.99011, 'muted', 'Across trials')
	"<path d=""M583.49527 130.81059 l33.6117 -33.539067"" fill=""none"" stroke=""#526267"" stroke-width=""1.96548"" marker-end=""url(#m1-arrow-ink)""/>"
	"<path d=""M583.1541 140.74231 l33.60067 33.67344"" fill=""none"" stroke=""#526267"" stroke-width=""1.96909"" marker-end=""url(#m1-arrow-ink)""/>"
	iLabel(702.18726, 48.991817, 'muted center', 'Transfer cohorts')
	iLabel(703.68127, 96.067505, 'phase center', '12 h transfer')
	iLabel(703.68127, 125.06749, 'muted center', 'Trace reactivated')
	iLabel(702.04309, 181.22014, 'phase center', '7 d transfer')
	iLabel(702.04309, 210.22014, 'muted center', 'Trace fades')
	"</g>"
	"<path d=""M423.01758 226.59267 H876.43766"" stroke=""#D6DDDC"" stroke-width=""1.89818""/>"
	"<g id=""m1-response-heterogeneity"">"
	iLabel(433.01758, 280.03986, 'heading plum', 'Higher response')
	iLabel(433.01758, 308.03986, 'heading plum', 'heterogeneity')
	iLabel(433.01758, 334.03986, 'muted', 'Across cells')
	"<path d=""M611.87005 292.03987 h68.02233"" fill=""none"" stroke=""#526267"" stroke-width=""2.81569"" marker-end=""url(#m1-arrow-ink)""/>"
	iLabel(696.61963, 297.34003, 'heading plum', 'Learning faster')
	"</g>"
	"</svg>"
];

SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig5L_MechanismModel.svg');
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, 'Unable to write the mechanism SVG: %s', SvgPath);
FileCleanup = onCleanup(@()fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
assignin('base', 'MechanismModelSvgPath', SvgPath);
fprintf('Wrote: %s\n', SvgPath);

function Hex = iHex(Color)
Hex = sprintf('#%02X%02X%02X', round(Color));
end

function Line = iLabel(X, Y, Class, Label)
Line = string(sprintf('<text x="%.10g" y="%.10g" class="%s">%s</text>', X, Y, Class, Label));
end

function Line = iMarker(Id, Color)
Line = string(sprintf(['<marker id="%s" markerUnits="userSpaceOnUse" markerWidth="13" markerHeight="13" ' ...
	'refX="12" refY="6.5" orient="auto"><path d="M0 0 L13 6.5 L0 13 Z" fill="%s"/></marker>'], Id, Color));
end

function Line = iNeuron(PositionAndStrength, Color)
Fill = iHex(255 - (255 - Color)*PositionAndStrength(3));
Line = string(sprintf(['<g transform="translate(%.10g %.10g)" stroke="%s" stroke-width="2.1" stroke-linecap="round">' ...
	'<path d="M0 -19 V-6 M0 -13 L-5 -17 M0 -13 L5 -18 M-4 3 L-11 9 M4 3 L11 9 M0 6 V16" fill="none"/>' ...
	'<path d="M0 -7 Q2 -4 6 3 Q7 6 3 7 H-3 Q-7 6 -6 3 Z" fill="%s"/></g>'], ...
	PositionAndStrength(1), PositionAndStrength(2), Fill, Fill));
end

function Line = iProjection(Source, Target, Bend, Rotation, Color)
Branch = Target + [4 27];
Terminals = Target + [-12 10; 12 9];
Rise = Source(2) - Branch(2);
TrunkPath = sprintf('M%g %g C%g %g %g %g %g %g', Source(1), Source(2), ...
	Source(1) + Bend, Source(2) - 0.36*Rise, Branch(1) - 0.4*Bend, Branch(2) + 0.43*Rise, Branch(1), Branch(2));
EndingPaths = sprintf(' M%g %g Q%g %g %g %g M%g %g Q%g %g %g %g', ...
	Branch(1), Branch(2), Target(1) - 7, Target(2) + 21, Terminals(1, 1), Terminals(1, 2), ...
	Branch(1), Branch(2), Target(1) + 9, Target(2) + 21, Terminals(2, 1), Terminals(2, 2));
FiberPath = [TrunkPath EndingPaths];
Transform = '';
if Rotation(1) ~= 0
	Transform = sprintf(' transform="rotate(%.10g %.10g %.10g)"', Rotation);
end
Line = string(sprintf(['<g class="thalamic-fiber" fill="none" stroke-linecap="round" stroke-linejoin="round"%s>' ...
	'<path d="%s" stroke="white" stroke-width="4.5"/><path d="%s" stroke="%s" stroke-width="2.4"/>' ...
	'<g fill="%s" stroke="white" stroke-width="1.1">' ...
	'<circle cx="%g" cy="%g" r="3.6"/><circle cx="%g" cy="%g" r="3"/><circle cx="%g" cy="%g" r="3"/></g></g>'], ...
	Transform, FiberPath, FiberPath, Color, Color, Source(1), Source(2), Terminals(1, 1), Terminals(1, 2), Terminals(2, 1), Terminals(2, 2)));
end
