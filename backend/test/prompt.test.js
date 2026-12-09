import test from 'node:test';
import assert from 'node:assert/strict';

import {
  CHAT_RESPONSE_SCHEMA,
  SCAN_RESPONSE_SCHEMA,
  SYSTEM_INSTRUCTION,
  buildChatRequest,
  buildRequest,
  buildScanRequest,
} from '../src/prompt.js';

test('the scan prompt carries the image and asks for JSON', () => {
  const request = buildScanRequest({ mimeType: 'image/jpeg', dataBase64: 'AAAA' });

  assert.equal(request.contents[0].parts.length, 2);
  assert.deepEqual(request.contents[0].parts[1], {
    inlineData: { mimeType: 'image/jpeg', data: 'AAAA' },
  });
  assert.match(request.contents[0].parts[0].text, /ingredients/i);
  assert.equal(request.generationConfig.responseMimeType, 'application/json');
  assert.equal(request.generationConfig.responseSchema, SCAN_RESPONSE_SCHEMA);
  assert.ok(request.generationConfig.temperature <= 0.4);
});

test('the chat prompt includes the message and the scanned ingredients', () => {
  const request = buildChatRequest({
    message: 'What can I cook tonight?',
    ingredients: ['Roma Tomato', 'Garlic'],
  });
  const text = request.contents[0].parts[0].text;

  assert.match(text, /What can I cook tonight\?/);
  assert.match(text, /Roma Tomato, Garlic/);
  assert.equal(request.generationConfig.responseSchema, CHAT_RESPONSE_SCHEMA);

  const withoutIngredients = buildChatRequest({ message: 'Hello?' });
  assert.match(withoutIngredients.contents[0].parts[0].text, /none recorded/);
});

test('the system instruction sets the safety and tone rules', () => {
  assert.match(SYSTEM_INSTRUCTION, /estimate/i);
  assert.match(SYSTEM_INSTRUCTION, /never claim medical/i);
  assert.match(SYSTEM_INSTRUCTION, /do not use emoji/i);
  assert.match(SYSTEM_INSTRUCTION, /JSON only/i);
});

test('schemas require the fields the Worker validates', () => {
  assert.deepEqual(SCAN_RESPONSE_SCHEMA.required, ['ingredients', 'suggestedDishes', 'calories']);
  const ingredient = SCAN_RESPONSE_SCHEMA.properties.ingredients.items;
  assert.deepEqual(ingredient.required, ['name', 'confidence']);
  assert.equal(SCAN_RESPONSE_SCHEMA.properties.ingredients.minItems, 1);
  assert.deepEqual(CHAT_RESPONSE_SCHEMA.required, ['reply']);
});

test('buildRequest routes by kind and rejects an unknown kind', () => {
  assert.equal(
    buildRequest({ kind: 'scan', mimeType: 'image/png', dataBase64: 'AAAA' }).generationConfig
      .responseSchema,
    SCAN_RESPONSE_SCHEMA,
  );
  assert.equal(
    buildRequest({ kind: 'chat', message: 'Hi' }).generationConfig.responseSchema,
    CHAT_RESPONSE_SCHEMA,
  );
  assert.throws(() => buildRequest({ kind: 'recipe' }), /unknown model input/);
});
