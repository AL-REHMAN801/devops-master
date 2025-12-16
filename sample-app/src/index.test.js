const request = require('supertest');
const app = require('../src/index');

describe('Sample App API Tests', () => {
    describe('GET /', () => {
        it('should return welcome message', async () => {
            const res = await request(app).get('/');
            expect(res.statusCode).toBe(200);
            expect(res.body.status).toBe('success');
            expect(res.body.message).toBe('Welcome to DevOps Sample Application');
        });
    });

    describe('GET /health', () => {
        it('should return health status', async () => {
            const res = await request(app).get('/health');
            expect(res.statusCode).toBe(200);
            expect(res.body.status).toBe('healthy');
            expect(res.body).toHaveProperty('uptime');
        });
    });

    describe('GET /api/info', () => {
        it('should return application info', async () => {
            const res = await request(app).get('/api/info');
            expect(res.statusCode).toBe(200);
            expect(res.body.application).toBe('DevOps Sample App');
            expect(res.body.version).toBe('1.0.0');
        });
    });

    describe('GET /api/users', () => {
        it('should return list of users', async () => {
            const res = await request(app).get('/api/users');
            expect(res.statusCode).toBe(200);
            expect(res.body).toHaveProperty('users');
            expect(Array.isArray(res.body.users)).toBe(true);
            expect(res.body.users.length).toBeGreaterThan(0);
        });
    });

    describe('POST /api/users', () => {
        it('should create a new user', async () => {
            const newUser = { name: 'Test User', role: 'Tester' };
            const res = await request(app).post('/api/users').send(newUser);
            expect(res.statusCode).toBe(201);
            expect(res.body.status).toBe('success');
            expect(res.body.user.name).toBe('Test User');
            expect(res.body.user.role).toBe('Tester');
        });

        it('should return 400 if name is missing', async () => {
            const res = await request(app).post('/api/users').send({ role: 'Tester' });
            expect(res.statusCode).toBe(400);
            expect(res.body.status).toBe('error');
        });
    });

    describe('GET /nonexistent', () => {
        it('should return 404 for unknown routes', async () => {
            const res = await request(app).get('/nonexistent');
            expect(res.statusCode).toBe(404);
            expect(res.body.status).toBe('error');
        });
    });
});
