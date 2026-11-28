//
//  KoreanParticleTests.swift
//  CountryProfileTests
//

@testable import CountryProfile
import Testing

@Suite("KoreanParticle")
struct KoreanParticleTests {
    @Test("받침 있는 한글로 끝나면 true", arguments: ["대한민국", "몽골", "일본", "네팔"])
    func hasFinalConsonant_받침있음_true(word: String) {
        #expect(KoreanParticle.hasFinalConsonant(word))
    }

    @Test("받침 없는 한글이나 한글이 아니면 false", arguments: ["미얀마", "라오스", "프랑스", "Korea", ""])
    func hasFinalConsonant_받침없음또는한글아님_false(word: String) {
        #expect(!KoreanParticle.hasFinalConsonant(word))
    }
}
