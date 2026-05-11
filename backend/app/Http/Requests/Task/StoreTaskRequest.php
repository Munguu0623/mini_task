<?php

namespace App\Http\Requests\Task;

use Illuminate\Foundation\Http\FormRequest;

class StoreTaskRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'title'       => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'status'      => ['required', 'in:pending,in_progress,completed'],
            'due_date'    => ['nullable', 'date_format:Y-m-d'],
        ];
    }

    public function messages(): array
    {
        return [
            'title.required'       => 'Гарчиг оруулна уу.',
            'title.max'            => 'Гарчиг хамгийн ихдээ 255 тэмдэгт байх ёстой.',
            'status.required'      => 'Төлөв сонгоно уу.',
            'status.in'            => 'Буруу төлөв сонгосон байна.',
            'due_date.date_format' => 'Огноо YYYY-MM-DD форматтай байх ёстой.',
        ];
    }
}
