-- Tabla alumnos con los 35 registros de prueba de la práctica 4.3
CREATE DATABASE IF NOT EXISTS pruebas;
USE pruebas;

CREATE TABLE alumnos (
id INT AUTO_INCREMENT PRIMARY KEY,
nombre VARCHAR(50) NOT NULL,
apellidos VARCHAR(100) NOT NULL,
edad INT,
email VARCHAR(100),
fecha_matricula DATE
);
INSERT INTO alumnos (nombre, apellidos, edad, email, fecha_matricula)
VALUES
('Carlos', 'García López', 20, 'carlos@email.com', '2026-09-01'),
('Laura', 'Martínez Pérez', 22, 'laura@email.com', '2026-09-02'),
('Pedro', 'Sánchez Ruiz', 19, 'pedro@email.com', '2026-09-03'),
('Ana', 'Fernández Torres', 21, 'ana@email.com', '2026-09-04'),
('Marta', 'López Martín', 23, 'marta@email.com', '2026-09-05'),
('Javier', 'González Ruiz', 20, 'javier.g@email.com', '2026-09-06'),
('Lucía', 'Ramírez Torres', 21, 'lucia.r@email.com', '2026-09-07'),
('Daniel', 'Moreno Díaz', 19, 'daniel.m@email.com', '2026-09-08'),
('Sofía', 'Jiménez Castro', 22, 'sofia.j@email.com', '2026-09-09'),
('Alejandro', 'Romero Gil', 23, 'alejandro.r@email.com', '2026-09-10'),
('Paula', 'Navarro León', 20, 'paula.n@email.com', '2026-09-11'),
('David', 'Torres Molina', 24, 'david.t@email.com', '2026-09-12'),
('Elena', 'Vázquez Herrera', 19, 'elena.v@email.com', '2026-09-13'),
('Mario', 'Serrano Ortiz', 21, 'mario.s@email.com', '2026-09-14'),
('Carmen', 'Ramos Vega', 22, 'carmen.r@email.com', '2026-09-15'),
('Álvaro', 'Castillo Flores', 20, 'alvaro.c@email.com', '2026-09-16'),
('Irene', 'Medina Santos', 23, 'irene.m@email.com', '2026-09-17'),
('Adrián', 'Cortés Rubio', 19, 'adrian.c@email.com', '2026-09-18'),
('Marta', 'Delgado Núñez', 21, 'marta.d@email.com', '2026-09-19'),
('Diego', 'Ortega Marín', 24, 'diego.o@email.com', '2026-09-20'),
('Claudia', 'Iglesias Cano', 20, 'claudia.i@email.com', '2026-09-21'),
('Pablo', 'Reyes Vidal', 22, 'pablo.r@email.com', '2026-09-22'),
('Alba', 'Méndez Prieto', 19, 'alba.m@email.com', '2026-09-23'),
('Sergio', 'Aguilar Campos', 23, 'sergio.a@email.com', '2026-09-24'),
('Nuria', 'Lorenzo Peña', 21, 'nuria.l@email.com', '2026-09-25'),
('Raúl', 'Fuentes Blanco', 20, 'raul.f@email.com', '2026-09-26'),
('Andrea', 'Carrasco Soler', 22, 'andrea.c@email.com', '2026-09-27'),
('Hugo', 'Caballero Pardo', 19, 'hugo.c@email.com', '2026-09-28'),
('Marina', 'Requena Vidal', 24, 'marina.r@email.com', '2026-09-29'),
('Óscar', 'Campos Rojas', 21, 'oscar.c@email.com', '2026-09-30'),
('Eva', 'Herrero Lozano', 20, 'eva.h@email.com', '2026-09-01'),
('Iván', 'Santos Molina', 23, 'ivan.s@email.com', '2026-09-02'),
('Alicia', 'Pascual Romero', 19, 'alicia.p@email.com', '2026-09-03'),
('Rubén', 'Crespo Martín', 22, 'ruben.c@email.com', '2026-09-04'),
('Patricia', 'Vega Domínguez', 21, 'patricia.v@email.com', '2026-09-05');
SELECT COUNT(*) AS total_alumnos FROM alumnos;
