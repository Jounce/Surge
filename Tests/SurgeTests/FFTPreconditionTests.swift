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

// XCTest cannot catch a failed precondition, so these tests use
// Swift Testing exit tests, which run the code in a child process.
// Exit tests require Swift 6.2 or later and are not available on
// iOS, tvOS, or watchOS.
#if compiler(>=6.2) && canImport(Testing) && os(macOS)

import Testing

@testable import Surge

struct FFTPreconditionTests {
    @Test
    func fftRejectsFloatInputWithSixSamples() async {
        await #expect(processExitsWith: .failure) {
            _ = fft([Float](repeating: 1, count: 6))
        }
    }

    @Test
    func fftRejectsDoubleInputWithSixSamples() async {
        await #expect(processExitsWith: .failure) {
            _ = fft([Double](repeating: 1, count: 6))
        }
    }

    @Test
    func fftRejectsEmptyInput() async {
        await #expect(processExitsWith: .failure) {
            _ = fft([Float]())
        }
    }
}

#endif
