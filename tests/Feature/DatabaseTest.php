<?php

use Illuminate\Support\Facades\DB;

it('runs the tests against MySQL', function () {
    expect(DB::connection()->getDriverName())->toBe('mysql');
});
