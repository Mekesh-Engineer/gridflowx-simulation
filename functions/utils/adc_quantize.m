function [V_quant, code] = adc_quantize(V_in, bits, V_ref)
% ADC_QUANTIZE - Models an N-bit Successive Approximation ADC stage
% Inputs:
%   V_in  - Analog input voltage (V)
%   bits  - Quantizer bit depth (e.g., 12)
%   V_ref - Full-scale ADC reference potential (e.g., 3.30 V)
% Outputs:
%   V_quant - Reconstructed quantized analog potential (V)
%   code    - Digital discrete integer count [0, 2^bits - 1]

max_count = (2^bits) - 1;
V_clamped = max(0.0, min(V_ref, V_in));

% Ideal uniform quantization staircase
code    = round((V_clamped / V_ref) * max_count);
V_quant = (code / max_count) * V_ref;
end