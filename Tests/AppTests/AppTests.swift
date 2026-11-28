import Testing

@testable import App

@Test func cnNormalizesWhitespaceAndNils() {
    let result = cn("  px-4   py-2 ", nil, "", "text-sm", "  rounded-xl  ")
    #expect(result == "px-4 py-2 text-sm rounded-xl")
}

@Test func exampleSchemaRejectsEmptyHeadline() {
    let invalid = ExampleOverview(
        eyebrow: "Test",
        headline: "   ",
        subheadline: "Valid subheadline",
        items: [
            ExampleFeatureItem(
                id: "1",
                title: "Item",
                summary: "Summary",
                badge: "Core",
                iconName: "sparkles"
            )
        ]
    )

    #expect(throws: ExampleValidationError.self) {
        try ExampleSchema.validate(invalid)
    }
}
