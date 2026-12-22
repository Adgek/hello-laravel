<?php

test('the health check endpoint used by deploys responds ok', function () {
    $this->get('/up')->assertOk();
});
