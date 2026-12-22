<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">

        <title>Hello, world - {{ config('app.name', 'Laravel') }}</title>

        <link rel="icon" href="/favicon.ico" sizes="any">
        <link rel="icon" href="/favicon.svg" type="image/svg+xml">

        <style>
            body { font-family: ui-sans-serif, system-ui, sans-serif; margin: 0; min-height: 100vh; display: flex; flex-direction: column; align-items: center; justify-content: center; background: #fdfdfc; color: #1b1b18; }
            nav { position: absolute; top: 1.5rem; right: 1.5rem; display: flex; gap: 1rem; font-size: 0.875rem; }
            nav a { color: inherit; }
            h1 { font-size: 3rem; font-weight: 600; }
        </style>
    </head>
    <body>
        @if (Route::has('login'))
            <nav>
                @auth
                    <a href="{{ route('dashboard') }}">Dashboard</a>
                @else
                    <a href="{{ route('login') }}">Log in</a>
                    @if (Route::has('register'))
                        <a href="{{ route('register') }}">Register</a>
                    @endif
                @endauth
            </nav>
        @endif

        <main>
            <h1>Hello, world</h1>
        </main>
    </body>
</html>
