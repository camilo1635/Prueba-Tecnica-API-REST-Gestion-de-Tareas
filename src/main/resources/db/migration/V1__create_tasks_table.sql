CREATE TABLE tasks (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

-- Índice para búsquedas por estado
CREATE INDEX idx_task_status ON tasks (status);

-- Índice para ordenamientos por fecha
CREATE INDEX idx_task_created_at ON tasks (created_at);
