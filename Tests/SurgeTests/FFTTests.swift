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

import XCTest

@testable import Surge

class FFTTests: XCTestCase {
    let floatAccuracy: Float = 1e-5
    let doubleAccuracy: Double = 1e-12

    // MARK: - Fast Fourier Transform - Float

    func test_fft_float_one_sample() {
        XCTAssertEqual(fft([3] as [Float]), [6], accuracy: floatAccuracy)
    }

    func test_fft_float_constant() {
        let input: [Float] = [1, 1, 1, 1]
        XCTAssertEqual(fft(input), [2, 0, 0, 0], accuracy: floatAccuracy)
    }

    func test_fft_float_cosine() {
        let input: [Float] = (0..<8).map { cos(2 * .pi * Float($0) / 8) }
        XCTAssertEqual(fft(input), [0, 1, 0, 0, 0, 0, 0, 1], accuracy: floatAccuracy)
    }

    // MARK: - Fast Fourier Transform - Double

    func test_fft_double_one_sample() {
        XCTAssertEqual(fft([3] as [Double]), [6], accuracy: doubleAccuracy)
    }

    func test_fft_double_constant() {
        let input: [Double] = [1, 1, 1, 1]
        XCTAssertEqual(fft(input), [2, 0, 0, 0], accuracy: doubleAccuracy)
    }

    func test_fft_double_cosine() {
        let input: [Double] = (0..<8).map { cos(2 * .pi * Double($0) / 8) }
        XCTAssertEqual(fft(input), [0, 1, 0, 0, 0, 0, 0, 1], accuracy: doubleAccuracy)
    }
}
