// The MySQL connection, shared by the API (index.js) and the static export (export.js).
// Settings come from .env (copy .env.example to start).
import mysql from 'mysql2/promise'

const env = process.env
export const DB_NAME = env.DB_NAME ?? 'mga_sangay_ni_pepe'
export const DB_HOST = env.DB_HOST ?? 'localhost'

export const createPool = () =>
  mysql.createPool({
    host: DB_HOST,
    port: Number(env.DB_PORT ?? 3306),
    user: env.DB_USER ?? 'root',
    password: env.DB_PASSWORD ?? '',
    database: DB_NAME,
    charset: 'utf8mb4',
    connectionLimit: 5,
  })
