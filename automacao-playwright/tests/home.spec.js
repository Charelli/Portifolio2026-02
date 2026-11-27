const { test, expect } = require('@playwright/test');

test('abre a página inicial da loja', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveURL('http://localhost:3030/');
});