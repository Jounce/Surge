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

/// Checks that `count` is a supported length for the radix-2 transform.
private func preconditionFFTInputCount(_ count: Int, file: StaticString = #file, line: UInt = #line) {
    precondition(
        count > 0 && count & (count - 1) == 0,
        "fft requires an input length that is a power of two (1, 2, 4, 8, ...), but the input has \(count) elements",
        file: file,
        line: line
    )
}

/// Computes the magnitudes of the discrete Fourier transform of `input`,
/// using a radix-2 fast Fourier transform.
///
/// - Precondition: `input.count` is a power of two (1, 2, 4, 8, ...).
///   Pad the input with zeros to the next power of two if necessary.
///
/// - Parameter input: The real-valued input samples.
/// - Returns: The magnitudes of the transform, scaled by `2 / input.count`,
///   with one value for each input sample.
public func fft(_ input: [Float]) -> [Float] {
    preconditionFFTInputCount(input.count)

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

/// Computes the magnitudes of the discrete Fourier transform of `input`,
/// using a radix-2 fast Fourier transform.
///
/// - Precondition: `input.count` is a power of two (1, 2, 4, 8, ...).
///   Pad the input with zeros to the next power of two if necessary.
///
/// - Parameter input: The real-valued input samples.
/// - Returns: The magnitudes of the transform, scaled by `2 / input.count`,
///   with one value for each input sample.
public func fft(_ input: [Double]) -> [Double] {
    preconditionFFTInputCount(input.count)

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
