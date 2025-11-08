describe('Todos app e2e', () => {
  const apiBase = 'http://localhost:4000';

  beforeEach(() => {
    cy.request('POST', `${apiBase}/__reset`, { todos: [
      { id: 'a1', title: 'e2e todo', completed: false }
    ]});
    cy.visit('/');
  });

  it('shows existing todo and can add one', () => {
    cy.contains('e2e todo');
    cy.get('input[placeholder="New todo"]').type('from cypress');
    cy.get('button').contains('Add').click();
    cy.contains('from cypress');
  });
});
