<?php

namespace App\OpenApi;

use OpenApi\Attributes as OA;

#[OA\Info(title: 'Mini Task Management API', version: '1.0.0', description: 'Laravel + Sanctum token-based REST API')]
#[OA\Server(url: 'http://localhost:8000/api/v1', description: 'Local development server')]
#[OA\SecurityScheme(securityScheme: 'sanctum', type: 'http', scheme: 'bearer', bearerFormat: 'Token', description: 'Paste the token from /login response here')]
#[OA\Schema(schema: 'SuccessResponse', properties: [
    new OA\Property(property: 'success', type: 'boolean', example: true),
    new OA\Property(property: 'message', type: 'string', example: 'Operation successful.'),
])]
#[OA\Schema(schema: 'ErrorResponse', properties: [
    new OA\Property(property: 'success', type: 'boolean', example: false),
    new OA\Property(property: 'message', type: 'string', example: 'Something went wrong.'),
    new OA\Property(property: 'errors', type: 'object', nullable: true),
])]
#[OA\Schema(schema: 'Task', properties: [
    new OA\Property(property: 'id', type: 'integer', example: 1),
    new OA\Property(property: 'title', type: 'string', example: 'Fix login bug'),
    new OA\Property(property: 'description', type: 'string', nullable: true, example: 'Users cannot log in'),
    new OA\Property(property: 'status', type: 'string', enum: ['pending', 'in_progress', 'completed'], example: 'pending'),
    new OA\Property(property: 'due_date', type: 'string', format: 'date', nullable: true, example: '2026-06-01'),
    new OA\Property(property: 'created_at', type: 'string', format: 'date-time'),
    new OA\Property(property: 'updated_at', type: 'string', format: 'date-time'),
])]
class Annotations
{
}
