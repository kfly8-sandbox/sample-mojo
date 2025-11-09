use Mojo::Base -strict;
use Test::More;
use Test::Mojo;
use FindBin;

my $t = Test::Mojo->new(Mojo::File->new("$FindBin::Bin/../app.pl"));

# Test GET /todos - empty list
$t->get_ok('/todos')
    ->status_is(200)
    ->json_is([]);

# Test POST /todos - create a todo
$t->post_ok('/todos' => json => { title => 'Buy milk' })
    ->status_is(201)
    ->json_has('/id')
    ->json_is('/title', 'Buy milk')
    ->json_is('/completed', 0);

my $todo_id = $t->tx->res->json->{id};

# Test GET /todos - list with one todo
$t->get_ok('/todos')
    ->status_is(200)
    ->json_is('/0/title', 'Buy milk');

# Test GET /todos/:id - get specific todo
$t->get_ok("/todos/$todo_id")
    ->status_is(200)
    ->json_is('/title', 'Buy milk')
    ->json_is('/completed', 0);

# Test PUT /todos/:id - update todo
$t->put_ok("/todos/$todo_id" => json => { completed => 1 })
    ->status_is(200)
    ->json_is('/completed', 1)
    ->json_is('/title', 'Buy milk');

# Test POST /todos - create another todo
$t->post_ok('/todos' => json => { title => 'Write tests', completed => 1 })
    ->status_is(201)
    ->json_is('/title', 'Write tests')
    ->json_is('/completed', 1);

# Test GET /todos - list with two todos
$t->get_ok('/todos')
    ->status_is(200)
    ->json_is('/0/title', 'Buy milk')
    ->json_is('/1/title', 'Write tests');

# Test DELETE /todos/:id - delete todo
$t->delete_ok("/todos/$todo_id")
    ->status_is(200)
    ->json_has('/message');

# Test GET /todos/:id - deleted todo not found
$t->get_ok("/todos/$todo_id")
    ->status_is(404)
    ->json_has('/error');

# Test POST /todos - without title (validation error)
$t->post_ok('/todos' => json => {})
    ->status_is(400)
    ->json_is('/error', 'Title is required');

# Test GET /todos/:id - non-existent todo
$t->get_ok('/todos/999')
    ->status_is(404)
    ->json_is('/error', 'Todo not found');

# Test DELETE /todos/:id - non-existent todo
$t->delete_ok('/todos/999')
    ->status_is(404)
    ->json_is('/error', 'Todo not found');

done_testing();
