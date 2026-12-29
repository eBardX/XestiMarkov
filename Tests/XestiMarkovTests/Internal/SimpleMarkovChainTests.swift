// © 2026 John Gary Pusey (see LICENSE.md)

import Testing
@testable import XestiMarkov

struct SimpleMarkovChainTests {
}

// MARK: -

extension SimpleMarkovChainTests {
    @Test
    func next_excludedOnlySuccessor_returnsNil() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2, by: 3)

        var markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(MockRandomNumberGenerator(seed: 0)))

        #expect(markovChain.next(after: 1, excluding: 2) == nil)
    }

    @Test
    func next_excludedSuccessor_isNeverChosen() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2, by: 1_000)
        accum.increment(inIndex: 1, outIndex: 3, by: 1)

        var markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(MockRandomNumberGenerator(seed: 0)))

        for _ in 0..<20 {
            #expect(markovChain.next(after: 1, excluding: 2) == 3)
        }
    }

    @Test
    func next_multipleTransitions() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2)
        accum.increment(inIndex: 1, outIndex: 2)
        accum.increment(inIndex: 1, outIndex: 3)

        let mockRng = MockRandomNumberGenerator(seed: 0)

        var markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(mockRng))

        let result = markovChain.next(after: 1)

        #expect(result == 2 || result == 3)
    }

    @Test
    func next_singleTransition() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2)
        accum.increment(inIndex: 1, outIndex: 2)
        accum.increment(inIndex: 1, outIndex: 2)

        let mockRng = MockRandomNumberGenerator(seed: 0)

        var markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(mockRng))

        #expect(markovChain.next(after: 1) == 2)
    }

    @Test
    func next_unknownInState() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2)

        let mockRng = MockRandomNumberGenerator(seed: 0)

        var markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(mockRng))

        #expect(markovChain.next(after: 99) == nil)
    }

    @Test
    func totalWeight_excluded() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2, by: 3)
        accum.increment(inIndex: 1, outIndex: 3, by: 4)

        let markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(MockRandomNumberGenerator(seed: 0)))

        #expect(markovChain.totalWeight(after: 1, excluding: 2) == 4)
        #expect(markovChain.totalWeight(after: 1, excluding: 99) == 7)
    }

    @Test
    func totalWeight_knownInState() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2, by: 3)
        accum.increment(inIndex: 1, outIndex: 3, by: 4)
        accum.increment(inIndex: 2, outIndex: 3, by: 5)

        let markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(MockRandomNumberGenerator(seed: 0)))

        #expect(markovChain.totalWeight(after: 1) == 7)
        #expect(markovChain.totalWeight(after: 2) == 5)
    }

    @Test
    func totalWeight_unknownInState() {
        var accum = Accumulator()

        accum.increment(inIndex: 1, outIndex: 2, by: 3)

        let markovChain = SimpleMarkovChain(accumulator: accum,
                                            rng: AnyRandomNumberGenerator(MockRandomNumberGenerator(seed: 0)))

        #expect(markovChain.totalWeight(after: 99) == 0)
    }
}
