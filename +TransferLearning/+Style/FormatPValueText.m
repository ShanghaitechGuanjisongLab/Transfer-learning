function pText = FormatPValueText(pValue)
%FORMATPVALUEText Format a P value for display in a figure.
%   P values greater than 0.05 are shown as "n.s.".
%   P values from 0.001 through 0.05 are shown with three decimals.
%   P values below 0.001 are shown as "p<0.001".
if nargin < 1 || ~isscalar(pValue) || ~isfinite(pValue)
    pText = "";
    return;
end

if pValue > 0.05
    pText = "n.s.";
elseif pValue < 0.001
    pText = "p<0.001";
else
    pText = sprintf("p=%.3f", pValue);
end
end
