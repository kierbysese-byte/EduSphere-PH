import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import dotenv from 'dotenv';
import proxy from 'express-http-proxy';
import jwt from 'jsonwebtoken';

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'secret';

app.use(helmet());
app.use(cors());
app.use(morgan('dev'));

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'up', service: 'api-gateway' });
});

// Authentication Middleware
const authenticate = (req: any, res: any, next: any) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  const token = authHeader.split(' ')[1];
  try {
    const decoded = jwt.verify(token, JWT_SECRET) as any;
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token' });
  }
};

// Routes mapping
const SERVICES = {
  auth: process.env.AUTH_SERVICE_URL || 'http://localhost:3001',
  academic: process.env.ACADEMIC_SERVICE_URL || 'http://localhost:3007',
};

// Public Routes
app.use('/v1/auth', proxy(SERVICES.auth, {
  proxyReqPathResolver: (req) => `/v1/auth${req.url}`,
}));

// Protected Routes
app.use('/v1/academic', authenticate, proxy(SERVICES.academic, {
  proxyReqPathResolver: (req) => `/v1/academic${req.url}`,
  proxyReqOptDecorator: (proxyReqOpts: any, srcReq: any) => {
    proxyReqOpts.headers['x-tenant-id'] = srcReq.user.tenant_id;
    return proxyReqOpts;
  },
}));

if (require.main === module) {
  app.listen(port, () => {
    console.log(`API Gateway listening on port ${port}`);
  });
}

export default app;
