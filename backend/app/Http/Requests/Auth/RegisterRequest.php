<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name'     => ['required', 'string', 'max:255'],
            'email'    => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ];
    }

    public function messages(): array
    {
        return [
            'name.required'      => 'Нэр оруулна уу.',
            'name.max'           => 'Нэр хамгийн ихдээ 255 тэмдэгт байх ёстой.',
            'email.required'     => 'Имэйл хаяг оруулна уу.',
            'email.email'        => 'Зөв имэйл хаяг оруулна уу.',
            'email.unique'       => 'Энэ имэйл хаяг аль хэдийн бүртгэгдсэн байна.',
            'password.required'  => 'Нууц үг оруулна уу.',
            'password.min'       => 'Нууц үг хамгийн багадаа 6 тэмдэгт байх ёстой.',
            'password.confirmed' => 'Нууц үг таарахгүй байна.',
        ];
    }
}
