/**
 * Deterministic stand-in for the Gemini binding.
 *
 * Same input, same output. It lets the Worker and the app run the whole loop
 * locally, and lets tests assert exact text. It never reads the image bytes.
 */
export function createMockGemini({ delayMs = 0 } = {}) {
  async function wait() {
    if (delayMs > 0) {
      await new Promise((resolve) => setTimeout(resolve, delayMs));
    }
  }

  return {
    async generate(input) {
      await wait();
      if (input.kind === 'scan') {
        return {
          ingredients: [
            { name: 'Roma Tomato', confidence: 0.96 },
            { name: 'Fresh Basil', confidence: 0.92 },
            { name: 'Garlic', confidence: 0.88 },
          ],
          suggestedDishes: [
            'Tuscan Creamy Chicken',
            'Roasted Tomato Basil Soup',
            'Creamy Basil Pasta',
          ],
          sauces: ['Basil Pesto', 'Tomato Sugo'],
          missingIngredients: ['Chicken Breast', 'Cream'],
          cookingTime: '30 min',
          calories: 450,
        };
      }
      if (input.kind === 'chat') {
        const ingredients = Array.isArray(input.ingredients) ? input.ingredients : [];
        const list =
          ingredients.length === 0
            ? 'what you have at home'
            : ingredients.slice(0, 4).join(', ');
        return {
          reply:
            `With ${list}, start with a quick pan sauce: soften garlic in olive oil, ` +
            'add the chopped ingredients and finish with pasta or rice. Taste, then add ' +
            'salt and pepper. These values are rough estimates, not nutritional advice.',
        };
      }
      throw new Error(`mock gemini received an unknown input: ${input.kind}`);
    },
  };
}
