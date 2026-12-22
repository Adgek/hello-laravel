<?php

test('the home page says hello world', function () {
    $this->get('/')
        ->assertOk()
        ->assertSeeText('Hello, world');
});
