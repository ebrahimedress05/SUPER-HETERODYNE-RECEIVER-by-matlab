# 📡 Superheterodyne Receiver Simulation using MATLAB

## 📌 Description

This project implements a full simulation of a **Superheterodyne Receiver** using MATLAB.
It demonstrates how multiple audio signals are transmitted using Frequency Division Multiplexing (FDM), then received, tuned, converted to an Intermediate Frequency (IF), filtered, and finally demodulated to recover the original signals.

---

## ⚙️ System Overview

The system simulates the following stages:

1. **Audio Preprocessing**

   * Two audio signals are loaded and converted to mono.

2. **Upsampling**

   * Signals are upsampled to allow proper RF modulation.

3. **RF Modulation (FDM)**

   * Each signal is modulated onto a different carrier frequency:

     * ( Fc1 = 100 ) kHz
     * ( Fc2 = 130 ) kHz

4. **Channel Combination**

   * The two modulated signals are combined into one transmitted signal.

5. **Noise Addition**

   * Gaussian noise is added to simulate a real communication channel.

6. **RF Tuning**

   * A bandpass filter selects the desired channel.

7. **Mixer (Frequency Conversion)**

   * The selected RF signal is mixed with a Local Oscillator (LO).
   * The signal is shifted to an Intermediate Frequency:

     * ( IF = 15 ) kHz

8. **IF Filtering**

   * A bandpass filter isolates the IF signal.

9. **Demodulation**

   * The IF signal is demodulated to recover the baseband audio.

10. **Audio Reconstruction**

* The recovered signal is filtered and downsampled.

---

## 🔁 Signal Flow

RF Input → Tuning Filter → Mixer (LO) → IF Filter → Demodulator → Output Audio

---

## ▶️ How to Run

1. Make sure the audio files are placed in the correct folder:

   * `audio/Short_QuranPalestine.wav`
   * `audio/Short_FM9090.wav`

2. Run the main script:

```id="runmain1"
main.m
```

---

## 🎧 Input / Output

### Input:

* Two audio signals:

  * Quran recitation
  * Radio broadcast

### Output:

* Recovered audio signal after full receiver processing
* Saved as:

```id="outsave1"
audio/output_signal.wav
```

---

## 📊 Results & Visualization

The simulation provides:

* Time-domain signals before and after processing
* Frequency spectrum of:

  * RF signal
  * IF signal
  * Baseband output
* Comparison between original and recovered audio

---

## 🧪 Key Parameters

| Parameter              | Value                |
| ---------------------- | -------------------- |
| Carrier Frequencies    | 100 kHz, 130 kHz     |
| Intermediate Frequency | 15 kHz               |
| Frequency Offset       | 500 Hz               |
| Upsampling Factor      | (as defined in code) |

---

## 🎯 Objectives

* Understand Superheterodyne receiver architecture
* Analyze frequency conversion using mixers
* Study the effect of noise and filtering
* Recover signals from multiplexed RF transmission

---

## ⚠️ Notes

* Carrier frequencies are chosen to avoid overlap after mixing.
* Noise is added to simulate realistic conditions.
* Proper filtering is essential for accurate signal recovery.

---

## 🛠 Requirements

* MATLAB (Signal Processing Toolbox recommended)

---

## 📷 Suggested Additions

For better presentation, consider adding:

* Block diagram of the system
* Plots of each stage
* Spectral analysis images

---

## 👤 Author

Ebrahim sami 

