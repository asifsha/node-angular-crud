const request = require('supertest');
const app = require('../src/index');

describe('Todos API', () => {
  const initial = [
    { id: '1111', title: 'one', completed: false },
    { id: '2222', title: 'two', completed: true }
  ];

  beforeEach(async () => {
    await request(app).post('/__reset').send({ todos: initial });
  });

  test('GET /todos returns list', async () => {
    const res = await request(app).get('/todos');
    expect(res.statusCode).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
    expect(res.body.length).toBe(2);
  });

  test('GET /todos/:id returns a todo', async () => {
    const res = await request(app).get('/todos/1111');
    expect(res.statusCode).toBe(200);
    expect(res.body.title).toBe('one');
  });

  test('POST /todos creates a todo', async () => {
    const res = await request(app).post('/todos').send({ title: 'three' });
    expect(res.statusCode).toBe(201);
    expect(res.body.id).toBeDefined();
    expect(res.body.title).toBe('three');

    const list = await request(app).get('/todos');
    expect(list.body.length).toBe(3);
  });

  test('PUT /todos/:id updates a todo', async () => {
    const res = await request(app).put('/todos/1111').send({ title: 'updated', completed: true });
    expect(res.statusCode).toBe(200);
    expect(res.body.title).toBe('updated');
    expect(res.body.completed).toBe(true);
  });

  test('DELETE /todos/:id deletes a todo', async () => {
    const res = await request(app).delete('/todos/2222');
    expect(res.statusCode).toBe(200);
    const list = await request(app).get('/todos');
    expect(list.body.length).toBe(1);
  });
});
