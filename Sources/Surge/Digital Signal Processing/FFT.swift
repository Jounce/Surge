// Copyright © 2014-2019 the Surge contributors
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.

import Accelerate

// MARK: - Fast Fourier Transform

/// Computes the normalized magnitudes of the discrete Fourier transform of `input`.
///
/// - Important: This function processes only the first power-of-two samples of `input`.
///   For an input of `n` samples, it transforms the first `2^floor(log2(n))` samples
///   and ignores the remaining samples in the transform.
///   For example, it transforms only the first 8 samples of a 10-sample input.
///   The result still has `n` elements:
///   the elements after the power-of-two prefix contain the absolute values
///   of the untransformed input samples.
///   All elements are scaled by `2 / n`, where `n` is the full input count.
///   To transform the full input, pad it with zeros to a power-of-two length.
///
/// - Parameter input: The real-valued samples to transform.
/// - Returns: An array of `n` elements, as described above.
public func fft(_ input: [Float]) -> [Float] {
    var real = [Float](input)
    var imaginary = [Float](repeating: 0.0, count: input.count)

    return real.withUnsafeMutableBufferPointer { realBuffer in
        imaginary.withUnsafeMutableBufferPointer { imaginaryBuffer in
            var splitComplex = DSPSplitComplex(
                realp: realBuffer.baseAddress!,
                imagp: imaginaryBuffer.baseAddress!
            )

            let length = vDSP_Length(floor(log2(Float(input.count))))
            let radix = FFTRadix(kFFTRadix2)
            let weights = vDSP_create_fftsetup(length, radix)
            withUnsafeMutablePointer(to: &splitComplex) { splitComplex in
                vDSP_fft_zip(weights!, splitComplex, 1, length, FFTDirection(FFT_FORWARD))
            }

            var magnitudes = [Float](repeating: 0.0, count: input.count)
            withUnsafePointer(to: &splitComplex) { splitComplex in
                magnitudes.withUnsafeMutableBufferPointer { magnitudes in
                    vDSP_zvmags(splitComplex, 1, magnitudes.baseAddress!, 1, vDSP_Length(input.count))
                }
            }

            var normalizedMagnitudes = [Float](repeating: 0.0, count: input.count)
            normalizedMagnitudes.withUnsafeMutableBufferPointer { normalizedMagnitudes in
                vDSP_vsmul(sqrt(magnitudes), 1, [2.0 / Float(input.count)], normalizedMagnitudes.baseAddress!, 1, vDSP_Length(input.count))
            }

            vDSP_destroy_fftsetup(weights)

            return normalizedMagnitudes
        }
    }
}

/// Computes the normalized magnitudes of the discrete Fourier transform of `input`.
///
/// - Important: This function processes only the first power-of-two samples of `input`.
///   For an input of `n` samples, it transforms the first `2^floor(log2(n))` samples
///   and ignores the remaining samples in the transform.
///   For example, it transforms only the first 8 samples of a 10-sample input.
///   The result still has `n` elements:
///   the elements after the power-of-two prefix contain the absolute values
///   of the untransformed input samples.
///   All elements are scaled by `2 / n`, where `n` is the full input count.
///   To transform the full input, pad it with zeros to a power-of-two length.
///
/// - Parameter input: The real-valued samples to transform.
/// - Returns: An array of `n` elements, as described above.
public func fft(_ input: [Double]) -> [Double] {
    var real = [Double](input)
    var imaginary = [Double](repeating: 0.0, count: input.count)

    return real.withUnsafeMutableBufferPointer { realBuffer in
        imaginary.withUnsafeMutableBufferPointer { imaginaryBuffer in
            var splitComplex = DSPDoubleSplitComplex(
                realp: realBuffer.baseAddress!,
                imagp: imaginaryBuffer.baseAddress!
            )

            let length = vDSP_Length(floor(log2(Float(input.count))))
            let radix = FFTRadix(kFFTRadix2)
            let weights = vDSP_create_fftsetupD(length, radix)
            withUnsafeMutablePointer(to: &splitComplex) { splitComplex in
                vDSP_fft_zipD(weights!, splitComplex, 1, length, FFTDirection(FFT_FORWARD))
            }

            var magnitudes = [Double](repeating: 0.0, count: input.count)
            withUnsafePointer(to: &splitComplex) { splitComplex in
                magnitudes.withUnsafeMutableBufferPointer { magnitudes in
                    vDSP_zvmagsD(splitComplex, 1, magnitudes.baseAddress!, 1, vDSP_Length(input.count))
                }
            }

            var normalizedMagnitudes = [Double](repeating: 0.0, count: input.count)
            normalizedMagnitudes.withUnsafeMutableBufferPointer { normalizedMagnitudes in
                vDSP_vsmulD(sqrt(magnitudes), 1, [2.0 / Double(input.count)], normalizedMagnitudes.baseAddress!, 1, vDSP_Length(input.count))
            }

            vDSP_destroy_fftsetupD(weights)

            return normalizedMagnitudes
        }
    }
}
