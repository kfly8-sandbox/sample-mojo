#!/usr/bin/env perl
use Mojolicious::Lite -signatures;
use Mojo::JSON qw(decode_json encode_json);

# In-memory TODO storage
my $todos = [];
my $next_id = 1;

# GET /todos - Get all todos
get '/todos' => sub ($c) {
    $c->render(json => $todos);
};

# GET /todos/:id - Get a specific todo
get '/todos/:id' => sub ($c) {
    my $id = $c->param('id');
    my ($todo) = grep { $_->{id} == $id } @$todos;

    if ($todo) {
        $c->render(json => $todo);
    } else {
        $c->render(json => { error => 'Todo not found' }, status => 404);
    }
};

# POST /todos - Create a new todo
post '/todos' => sub ($c) {
    my $data = $c->req->json;

    unless ($data && $data->{title}) {
        return $c->render(json => { error => 'Title is required' }, status => 400);
    }

    my $todo = {
        id => $next_id++,
        title => $data->{title},
        completed => $data->{completed} // 0,
        created_at => time,
    };

    push @$todos, $todo;
    $c->render(json => $todo, status => 201);
};

# PUT /todos/:id - Update a todo
put '/todos/:id' => sub ($c) {
    my $id = $c->param('id');
    my $data = $c->req->json;
    my ($todo) = grep { $_->{id} == $id } @$todos;

    unless ($todo) {
        return $c->render(json => { error => 'Todo not found' }, status => 404);
    }

    $todo->{title} = $data->{title} if defined $data->{title};
    $todo->{completed} = $data->{completed} if defined $data->{completed};
    $todo->{updated_at} = time;

    $c->render(json => $todo);
};

# DELETE /todos/:id - Delete a todo
del '/todos/:id' => sub ($c) {
    my $id = $c->param('id');
    my $count = @$todos;
    @$todos = grep { $_->{id} != $id } @$todos;

    if (@$todos < $count) {
        $c->render(json => { message => 'Todo deleted successfully' });
    } else {
        $c->render(json => { error => 'Todo not found' }, status => 404);
    }
};

app->start;
