const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { v4: uuidv4 } = require('uuid');

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(bodyParser.json());

let todos = [
  { id: uuidv4(), title: 'Sample todo', completed: false }
];

// GET /todos
app.get('/todos', (req, res) => {
  res.json(todos);
});

// GET /todos/:id
app.get('/todos/:id', (req, res) => {
  const t = todos.find(x => x.id === req.params.id);
  if (!t) return res.status(404).json({ message: 'Not found' });
  res.json(t);
});

// POST /todos
app.post('/todos', (req, res) => {
  const { title, completed = false } = req.body;
  if (!title) return res.status(400).json({ message: 'title is required' });
  const newTodo = { id: uuidv4(), title, completed };
  todos.push(newTodo);
  res.status(201).json(newTodo);
});

// PUT /todos/:id
app.put('/todos/:id', (req, res) => {
  const { title, completed } = req.body;
  const idx = todos.findIndex(x => x.id === req.params.id);
  if (idx === -1) return res.status(404).json({ message: 'Not found' });
  const updated = { ...todos[idx], ...(title !== undefined ? { title } : {}), ...(completed !== undefined ? { completed } : {}) };
  todos[idx] = updated;
  res.json(updated);
});

// DELETE /todos/:id
app.delete('/todos/:id', (req, res) => {
  const idx = todos.findIndex(x => x.id === req.params.id);
  if (idx === -1) return res.status(404).json({ message: 'Not found' });
  const [deleted] = todos.splice(idx, 1);
  res.json(deleted);
});

// utility route for tests to reset data (not for production)
app.post('/__reset', (req, res) => {
  todos = req.body.todos || [];
  res.json({ ok: true });
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server listening on http://localhost:${PORT}`);
  });
}

module.exports = app;
