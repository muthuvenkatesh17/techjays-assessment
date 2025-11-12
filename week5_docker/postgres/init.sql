-- Create databases
CREATE DATABASE blog_db;
CREATE DATABASE ecommerce_db;
CREATE DATABASE movie_db;
CREATE DATABASE chat_db;

-- Connect to blog_db and create extensions
\c blog_db
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Connect to ecommerce_db and create extensions
\c ecommerce_db
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Connect to movie_db and create extensions
\c movie_db
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Connect to chat_db and create extensions
\c chat_db
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
