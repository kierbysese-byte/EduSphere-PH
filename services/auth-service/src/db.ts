import { Pool } from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

export const query = async (text: string, params: any[], tenantId?: string) => {
  const client = await pool.connect();
  try {
    if (tenantId) {
      await client.query('BEGIN');
      await client.query("SELECT set_config('app.tenant_id', $1, true)", [tenantId]);
      const res = await client.query(text, params);
      await client.query('COMMIT');
      return res;
    } else {
      // For registration or login where tenant context might not be in session yet
      return await client.query(text, params);
    }
  } catch (err) {
    if (tenantId) await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
};

export default pool;
