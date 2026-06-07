import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import dotenv from 'dotenv';
import { query } from './db';

dotenv.config();

const app = express();
const port = process.env.PORT || 3007;

app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());

// Middleware to resolve tenant_id from JWT (placeholder)
app.use((req: any, res, next) => {
  req.tenantId = req.headers['x-tenant-id'] || '00000000-0000-0000-0000-000000000000'; // Example UUID
  next();
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'up', service: 'academic-service' });
});

// AM-01: School Year Management
app.get('/v1/academic/school-years', async (req: any, res) => {
  try {
    const result = await query('SELECT * FROM school_years WHERE deleted_at IS NULL', [], req.tenantId);
    res.json({ data: result.rows });
  } catch (err: any) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/v1/academic/school-years', async (req: any, res) => {
  const { name, start_date, end_date } = req.body;
  try {
    const result = await query(
      'INSERT INTO school_years (name, start_date, end_date, tenant_id, institution_id) VALUES ($1, $2, $3, $4, $4) RETURNING *',
      [name, start_date, end_date, req.tenantId],
      req.tenantId
    );
    res.status(201).json({ data: result.rows[0] });
  } catch (err: any) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/v1/academic/school-years/:id/activate', async (req: any, res) => {
  const { id } = req.params;
  try {
    // The trigger trg_enforce_active_school_year handles deactivating others
    const result = await query(
      "UPDATE school_years SET status = 'Active' WHERE id = $1 RETURNING *",
      [id],
      req.tenantId
    );
    if (result.rowCount === 0) {
        return res.status(404).json({ error: 'School year not found' });
    }
    res.json({ data: result.rows[0] });
  } catch (err: any) {
    res.status(500).json({ error: err.message });
  }
});

// AM-02: Semester Management
app.get('/v1/academic/semesters', async (req: any, res) => {
    const { school_year_id } = req.query;
    try {
      const result = await query(
        'SELECT * FROM semesters WHERE school_year_id = $1 AND deleted_at IS NULL',
        [school_year_id],
        req.tenantId
      );
      res.json({ data: result.rows });
    } catch (err: any) {
      res.status(500).json({ error: err.message });
    }
});

if (require.main === module) {
  app.listen(port, () => {
    console.log(`Academic Service listening on port ${port}`);
  });
}

export default app;
