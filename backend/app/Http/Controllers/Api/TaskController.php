<?php

namespace App\Http\Controllers\Api;

use App\Helpers\ApiResponse;
use App\Http\Controllers\Controller;
use App\Http\Requests\Task\StoreTaskRequest;
use App\Http\Requests\Task\UpdateTaskRequest;
use App\Http\Resources\TaskResource;
use App\Models\Task;
use Illuminate\Http\JsonResponse;
use OpenApi\Attributes as OA;

class TaskController extends Controller
{
    #[OA\Get(
        path: '/tasks',
        tags: ['Tasks'],
        summary: 'Get paginated task list',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'page', in: 'query', required: false, schema: new OA\Schema(type: 'integer', example: 1)),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Tasks retrieved successfully',
                content: new OA\JsonContent(properties: [
                    new OA\Property(property: 'success', type: 'boolean', example: true),
                    new OA\Property(property: 'message', type: 'string', example: 'Tasks retrieved successfully.'),
                    new OA\Property(property: 'data', type: 'object', properties: [
                        new OA\Property(property: 'tasks', type: 'array', items: new OA\Items(ref: '#/components/schemas/Task')),
                        new OA\Property(property: 'pagination', type: 'object', properties: [
                            new OA\Property(property: 'current_page', type: 'integer', example: 1),
                            new OA\Property(property: 'last_page', type: 'integer', example: 3),
                            new OA\Property(property: 'per_page', type: 'integer', example: 10),
                            new OA\Property(property: 'total', type: 'integer', example: 25),
                        ]),
                    ]),
                ])
            ),
            new OA\Response(response: 401, description: 'Unauthenticated',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
        ]
    )]
    public function index(): JsonResponse
    {
        $tasks = auth()->user()
            ->tasks()
            ->latest()
            ->paginate(10);

        return ApiResponse::success('Даалгаврууд амжилттай авлаа.', [
            'tasks'      => TaskResource::collection($tasks->items()),
            'pagination' => [
                'current_page' => $tasks->currentPage(),
                'last_page'    => $tasks->lastPage(),
                'per_page'     => $tasks->perPage(),
                'total'        => $tasks->total(),
            ],
        ]);
    }

    #[OA\Post(
        path: '/tasks',
        tags: ['Tasks'],
        summary: 'Create a new task',
        security: [['sanctum' => []]],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['title', 'status'],
                properties: [
                    new OA\Property(property: 'title', type: 'string', example: 'Fix login bug'),
                    new OA\Property(property: 'description', type: 'string', nullable: true, example: 'Users cannot log in with email'),
                    new OA\Property(property: 'status', type: 'string', enum: ['pending', 'in_progress', 'completed'], example: 'pending'),
                    new OA\Property(property: 'due_date', type: 'string', format: 'date', nullable: true, example: '2026-06-01'),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 201, description: 'Task created successfully',
                content: new OA\JsonContent(properties: [
                    new OA\Property(property: 'success', type: 'boolean', example: true),
                    new OA\Property(property: 'message', type: 'string', example: 'Task created successfully.'),
                    new OA\Property(property: 'data', type: 'object', properties: [
                        new OA\Property(property: 'task', ref: '#/components/schemas/Task'),
                    ]),
                ])
            ),
            new OA\Response(response: 401, description: 'Unauthenticated',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
            new OA\Response(response: 422, description: 'Validation failed',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
        ]
    )]
    public function store(StoreTaskRequest $request): JsonResponse
    {
        $task = auth()->user()->tasks()->create($request->validated());

        return ApiResponse::success('Даалгавар амжилттай үүслээ.', [
            'task' => new TaskResource($task),
        ], 201);
    }

    #[OA\Get(
        path: '/tasks/{id}',
        tags: ['Tasks'],
        summary: 'Get a single task',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'id', in: 'path', required: true, schema: new OA\Schema(type: 'integer', example: 1)),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Task retrieved successfully',
                content: new OA\JsonContent(properties: [
                    new OA\Property(property: 'success', type: 'boolean', example: true),
                    new OA\Property(property: 'message', type: 'string', example: 'Task retrieved successfully.'),
                    new OA\Property(property: 'data', type: 'object', properties: [
                        new OA\Property(property: 'task', ref: '#/components/schemas/Task'),
                    ]),
                ])
            ),
            new OA\Response(response: 403, description: 'Unauthorized',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
            new OA\Response(response: 404, description: 'Not found',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
        ]
    )]
    public function show(Task $task): JsonResponse
    {
        $this->authorize('view', $task);

        return ApiResponse::success('Даалгавар амжилттай авлаа.', [
            'task' => new TaskResource($task),
        ]);
    }

    #[OA\Put(
        path: '/tasks/{id}',
        tags: ['Tasks'],
        summary: 'Update a task (partial update supported)',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'id', in: 'path', required: true, schema: new OA\Schema(type: 'integer', example: 1)),
        ],
        requestBody: new OA\RequestBody(
            content: new OA\JsonContent(properties: [
                new OA\Property(property: 'title', type: 'string', example: 'Updated title'),
                new OA\Property(property: 'description', type: 'string', nullable: true),
                new OA\Property(property: 'status', type: 'string', enum: ['pending', 'in_progress', 'completed'], example: 'in_progress'),
                new OA\Property(property: 'due_date', type: 'string', format: 'date', nullable: true, example: '2026-07-01'),
            ])
        ),
        responses: [
            new OA\Response(response: 200, description: 'Task updated successfully',
                content: new OA\JsonContent(properties: [
                    new OA\Property(property: 'success', type: 'boolean', example: true),
                    new OA\Property(property: 'message', type: 'string', example: 'Task updated successfully.'),
                    new OA\Property(property: 'data', type: 'object', properties: [
                        new OA\Property(property: 'task', ref: '#/components/schemas/Task'),
                    ]),
                ])
            ),
            new OA\Response(response: 403, description: 'Unauthorized',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
            new OA\Response(response: 404, description: 'Not found',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
            new OA\Response(response: 422, description: 'Validation failed',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
        ]
    )]
    public function update(UpdateTaskRequest $request, Task $task): JsonResponse
    {
        $this->authorize('update', $task);

        $task->update($request->validated());

        return ApiResponse::success('Даалгавар амжилттай шинэчлэгдлээ.', [
            'task' => new TaskResource($task),
        ]);
    }

    #[OA\Delete(
        path: '/tasks/{id}',
        tags: ['Tasks'],
        summary: 'Delete a task',
        security: [['sanctum' => []]],
        parameters: [
            new OA\Parameter(name: 'id', in: 'path', required: true, schema: new OA\Schema(type: 'integer', example: 1)),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Task deleted successfully',
                content: new OA\JsonContent(ref: '#/components/schemas/SuccessResponse')
            ),
            new OA\Response(response: 403, description: 'Unauthorized',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
            new OA\Response(response: 404, description: 'Not found',
                content: new OA\JsonContent(ref: '#/components/schemas/ErrorResponse')
            ),
        ]
    )]
    public function destroy(Task $task): JsonResponse
    {
        $this->authorize('delete', $task);

        $task->delete();

        return ApiResponse::success('Даалгавар амжилттай устгагдлаа.');
    }
}
