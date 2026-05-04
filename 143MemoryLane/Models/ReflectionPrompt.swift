//
//  ReflectionPrompt.swift
//  143MemoryLane
//

import Foundation

struct ReflectionPrompt: Identifiable, Hashable {
    let id: String
    let title: String
    let snippet: String

    static let all: [ReflectionPrompt] = [
        ReflectionPrompt(
            id: "gratitude",
            title: "Gratitude",
            snippet: "\n\nWhat am I grateful for today?"
        ),
        ReflectionPrompt(
            id: "highlight",
            title: "Highlight",
            snippet: "\n\nWhat was the brightest moment of this day?"
        ),
        ReflectionPrompt(
            id: "feeling",
            title: "Feeling",
            snippet: "\n\nHow did I feel, and what caused it?"
        ),
        ReflectionPrompt(
            id: "lesson",
            title: "Lesson",
            snippet: "\n\nWhat did I learn about myself or others?"
        ),
        ReflectionPrompt(
            id: "people",
            title: "People",
            snippet: "\n\nWho was with me, and what did we share?"
        ),
        ReflectionPrompt(
            id: "senses",
            title: "Senses",
            snippet: "\n\nWhat did I see, hear, smell, or touch that I want to remember?"
        ),
        ReflectionPrompt(
            id: "future",
            title: "Future me",
            snippet: "\n\nWhat would I like my future self to remember about today?"
        )
    ]
}
