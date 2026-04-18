clear, clc, close all
%% 1. Read Signals
% Read audio files
[x1, Fs] = audioread('Short_QuranPalestine.wav');
[x2, ~]  = audioread('Short_FM9090.wav'); 
% Convert to mono
if size(x1, 2) == 2
    x1 = mean(x1, 2); 
end
if size(x2, 2) == 2
    x2 = mean(x2, 2); 
end
% Zero-pad to equal length
L = max(length(x1), length(x2)); 
x1(end+1:L) = 0;                 
x2(end+1:L) = 0;                 
% Upsample for high-frequency modulation
up_factor = 10;                  
x1 = interp(x1, up_factor);      
x2 = interp(x2, up_factor);      
Fs = Fs * up_factor;             
% Define time vector
N = length(x1);                  
t = (0:N-1)'/ Fs;
figure('Name', 'Audio Signals Time Domain and frequncy domain', 'NumberTitle', 'off');
% Plot Signal 1 (Time)
subplot(2, 2, 1);
plot(t, x1, 'b'); 
title('Signal 1: QuranPalestine');
xlabel('Time (Seconds)');
ylabel('Amplitude');
grid on;
% Plot Signal 2 (Time)
subplot(2, 2, 2);
plot(t, x2, 'r'); 
title('Signal 2: FM9090');
xlabel('Time (Seconds)');
ylabel('Amplitude');
grid on;
% =================================================================
% Spectrum Signal 1 & BW for it 
% =================================================================
N1 = length(x1);
X1 = fftshift(abs(fft(x1))) / N1; 
f = linspace(-Fs/2, Fs/2, N1);
% Isolate positive frequencies
idx_zero = find(f >= 0, 1);
f_pos = f(idx_zero:end);
X1_pos = X1(idx_zero:end);
% Calculate BW based on positive side only
power1 = X1_pos.^2; 
cum_power1 = cumsum(power1) / sum(power1); 
idx_high1 = find(cum_power1 <= 0.99, 1, 'last'); 
BW1 = f_pos(idx_high1); % True Baseband BW
subplot(2, 2, 3); 
plot(f, X1, 'b'); 
hold on; 
xline(0, 'k--', 'LineWidth', 1.5); 
xline(BW1, 'k--', 'LineWidth', 1.5); 
title(['Signal 1 Spectrum (BW \approx ', num2str(round(BW1/1000, 2)), ' kHz)']);
legend('Spectrum', '99% BW Limits');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
hold off;
% =================================================================
% Spectrum Signal 2 & BW for it (DETECT IN POSITIVE BASEBAND ONLY)
% =================================================================
N2 = length(x2);
X2 = fftshift(abs(fft(x2))) / N2; 
% Isolate positive frequencies
X2_pos = X2(idx_zero:end);
% Calculate BW based on positive side only
power2 = X2_pos.^2;
cum_power2 = cumsum(power2) / sum(power2);
idx_high2 = find(cum_power2 <= 0.99, 1, 'last');
BW2 = f_pos(idx_high2); % True Baseband BW
subplot(2, 2, 4); 
plot(f, X2, 'r'); 
hold on; 
xline(0, 'k--', 'LineWidth', 1.5); 
xline(BW2, 'k--', 'LineWidth', 1.5); 
title(['Signal 2 Spectrum (BW \approx ', num2str(round(BW2/1000, 2)), ' kHz)']);
legend('Spectrum', '99% BW Limits');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
hold off;
%% 2. AM Modulation
% Define carrier frequencies
Fc1 = 100e3;
Fc2 = 130e3; 
% AM Modulation (DSB-SC)
s1 = x1 .* cos(2*pi*Fc1*t);
s2 = x2 .* cos(2*pi*Fc2*t);
% Combine FDM signal
FDM = s1 + s2; 
figure;
FDM_Spectrum = fftshift(abs(fft(FDM))) / N;
f_fdm = linspace(-Fs/2, Fs/2, N);
plot(f_fdm, FDM_Spectrum, 'b');
title('FDM Signal Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-200e3 200e3]);
%% 3. RF Stage: Band-Pass Filter (BPF) for Station Selection
station_choice = menu('Select Radio Station to Tune:', ...
                      'Quran Palestine', ...
                      'Radio FM 9090');
if station_choice == 1
    Fc_tune = Fc1;
    BW = 1.2 * BW1;
else 
    Fc_tune = Fc2;
    BW = 1.2 * BW2;
end
% The filter cuts from (Fc - BW) to (Fc + BW), total width = 2*BW
f_low = Fc_tune - BW;   
f_high = Fc_tune + BW;  
% Design and apply 6th-order Butterworth BPF
filter_order = 6;     
Fn = Fs / 2;           
[b, a] = butter(filter_order, [f_low, f_high]/Fn, 'bandpass');
RF_Output = filter(b, a, FDM);
figure('Name', 'RF Stage Spectrum');
RF_Spectrum = fftshift(abs(fft(RF_Output))) / N;
plot(f_fdm, RF_Spectrum, 'g'); 
title(['RF Stage Output Spectrum (Tuned to ', num2str(Fc_tune/1000), ' kHz)']);
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-200e3 200e3]);
%% 4. The Oscillator & Mixer Stage (Down-conversion to IF) - WITH FREQUENCY OFFSET
F_IF = 15e3;
freq_offset = 0; % Frequency offset
F_LO = Fc_tune + F_IF + freq_offset; 
% Generate LO and mix
LO_signal = cos(2 * pi * F_LO * t);
Mixer_Output = RF_Output .* LO_signal;
figure('Name', 'Mixer Output Spectrum');
Mixer_Spectrum = fftshift(abs(fft(Mixer_Output))) / N;
plot(f_fdm, Mixer_Spectrum, 'm');
title(['Mixer Output Spectrum (Shifted to IF, Offset = ', num2str(freq_offset), ' Hz)']);
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-300e3 300e3]);
%% 5. IF Stage: Band-Pass Filter (Centered at F_IF)
BW_IF = BW; 
f_low_IF = F_IF - BW_IF;   
f_high_IF = F_IF + BW_IF; 
filter_order_IF = 6;
% Apply IF Bandpass filter
[b_if, a_if] = butter(filter_order_IF, [f_low_IF, f_high_IF]/Fn, 'bandpass');
IF_Output = filter(b_if, a_if, Mixer_Output);
figure('Name', 'IF Stage Spectrum');
IF_Spectrum = fftshift(abs(fft(IF_Output))) / N;
plot(f_fdm, IF_Spectrum, 'c', 'LineWidth', 1.5);
title('IF Stage Output Spectrum (Filtered at 15 kHz)');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-200e3 200e3]);
%% 6. Baseband Detection (Demodulation Stage)
% ==================================================
F_Carrier_Baseband = F_IF;
% Baseband demodulation
Carrier_Baseband = cos(2 * pi * F_Carrier_Baseband * t);
Detected_Signal = IF_Output .* Carrier_Baseband;
% Apply Low-Pass Filter
Fc_LPF = BW; 
filter_order_LPF = 6;
[b_lpf, a_lpf] = butter(filter_order_LPF, Fc_LPF/Fn, 'low'); 
Baseband_Output = filter(b_lpf, a_lpf, Detected_Signal);
figure('Name', 'Final Baseband Spectrum');
Baseband_Spectrum = fftshift(abs(fft(Baseband_Output))) / N;
plot(f_fdm, Baseband_Spectrum, 'b', 'LineWidth', 1.5);
title(['Final Baseband Spectrum (Offset = ', num2str(freq_offset), ' Hz)']);
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
xlim([-30e3 30e3]);
%% 7. play sound
% Downsample and normalize for playback
final_audio = downsample(Baseband_Output, up_factor);
final_audio = final_audio / max(abs(final_audio)); 
sound(final_audio, Fs/up_factor);