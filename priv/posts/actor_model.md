---
title: Why the Actor Model Works
slug: actor-model
date: 2026-12-10
tags: [programming]
---
Every time I start a new project, a lot of the time I find the best way to design it is by breaking it down into smaller systems that talk to each other. This is the idea behind the actor model, and the more I use it the more I think that its one of the best ways to design software.

It is conceptually simple. Each actor is a sequential chunk of code. It has its own state, it reads one message at a time, and it never has to worry about anything else touching its data. When you have thousands of them all working together, the whole system runs concurrently.

The idea has been a thing since the 70s, and its built into a few languages like Erlang, Pony or as libraries in other languages like Python (Ray), Java (Akka), and Go (Proto.Actor). But you dont actually need a language like Erlang or framework that supports actors to be able to use the ideas behind them.

## What an Actor Is
An actor can be thought of three things:
- private state
- a mailbox
- a receive loop

That's pretty much it. When an actor gets a message in its mailbox it can do three things: change its own state, send messages to other actors, and start new actors. It cannot change another actor's state directly.

Erlang is one of the languages where the actor model became practical. Here's a tiny example with a counter actor:

```erlang
start() -> spawn(fun() -> loop(0) end).

loop(Count) ->
    receive
        increment ->
            loop(Count + 1);
        {get, From} ->
            From ! {count, Count},
            loop(Count)
    end.
```

`spawn` starts a new actor running `loop(0)`. Inside that actor, `receive` waits for a message. If the message is `increment`, then the actor loops again whilst incrementing its count state. If the message is a request for the count, then it sends the count back and keeps going.

The state itself just lives in the argument for `loop`. Theres no mutable variable anyone else can change. The only way to affect the counter is to send it a message, which it handles one at a time.

```mailbox
speed: 1000
```

## You Don't Actually Need an Actor Framework
One of my favorite things about the actor model is that you don't need a language with actor features built in. A lot of language already provide building blocks for it.

In Rust for example, there's `mpsc` which stands for multiple producer, single consumer. Multiple parts of a program can send message into a channel, while one is receiving them.

Here's the same counter from before but in Rust:
```rust
use std::sync::mpsc;
use std::thread;

enum Message {
    Increment,
    Get(mpsc::Sender<u64>),
}

fn start() -> mpsc::Sender<Message> {
    let (tx, rx) = mpsc::channel();

    thread::spawn(move || {
        let mut count = 0;

        for msg in rx {
            match msg {
                Message::Increment => count += 1,
                Message::Get(reply) => {
                    let _ = reply.send(count);
                }
            }
        }
    });

    tx
}
```

The channel is the mailbox, the thread is the actor, and the for loop is the receive loop. The count is owned only by the thread, so nothing else can touch it.

## No Shared Mutable State
Most bugs relating to concurrency come from two things touching the same data at the same time. This is called a race condition. Imagine a bank account with $100 in it, and two threads both trying to withdraw at once:

```
Thread A                  Thread B
read balance  -> 100
                          read balance  -> 100
write 100 - 30 = 70
                          write 100 - 50 = 50
```

Both withdrawals go through, but the balance says $50 instead of $20. This is because Thread B never saw Thread As change, so $30 just disappeared. This is typically fixed by using locks, however they bring their own problems: forgetting one, holding one too long, or two threads waiting on each other forever.

Actors avoid this issue. Make the account an actor, and each withdrawal is a message to it. The actor handles one message at a time so the second withdrawal always sees the result of the first transaction. There are no locks involved because theres nothing shared.

## Messages Make Concurrency Visible
In a program with lots of shared mutable state, figuring out what places in the code can change a piece of data means reading most of a codebase. Any function or any thread could possibly touch it.

With actors, the places that can change an actor's private state are contain within itself. If another part of the software wants to change this actor's state, it has to send it a message.

If the bank account has the wrong balance, you dont have to go and hunt what typo caused that. You can just look at what message it received and how it handled them.

## One Actor Per Thing
If your runtime makes actors cheap enough, you can make one for pretty much every independent thing in a problem. 

In a chat server, every connected user can get their own actor holding their connection, and every chat room can be an actor that keeps track of whos in it. When someone sends a message, their actor sends it to the room, and then the room forwards it to its users.

This sounds like a small detail, however it changes how code is shaped. Instead of one big loop juggling every connection, each actor only handles a small part. If one user has a slow connection only their actor needs to wait.

Another pro to this is the structure of your code starts to resemble the problem you are trying to solve. You dont have to think so much about thread and locks and just start thinking about how the things should talk to each other.

## Letting It Crash
This is the part that sold me on Elixir, and it's one of the things a good actor runtime can provide.

Actors can be linked or monitored so that when one dies, others get informed about it. Supervisors in Elixir are actors whose whole purpose is to watch and restart actors when they crash.

That can flip how errors get handled. Instead of trying to figure out every possible error, you can just let it crash and have something on the outside deal with the failure.

If the actor handling a chat user crashes on a weird message, the supervisor just restarts it with a clean state without having to restart anything else.

Supervisors in Elixir have strategies for restarting actors:
- **one for one:** only the actor that crashed gets restarted
- **one for all:** every actor under the supervisor restarts when one dies
- **rest for one:** the crashed actor and everything started after it restart

Picking the right one is really just describing which actors depend on which. If a cache and a request handler are independent then the choice is one for one. If the request handler cant work without its database connection, then restarting them together makes sense.

## Cheap Actors
If actors were super expensive none of this would work. A fresh Elixir process is only a few kilobytes of memory, and the scheduler switches between them without making the operating system do so.

Go does something similar with its goroutines, and Rust's asynchronous runtimes can schedule a large amount of tasks too. By themselves they arent actors, but you can very easily make them with these tools.

## Where It Doesnt Fit
However amazing the actor model is, there are a few places where it can get in the way.

The biggest one being shared state that everything needs to read. If you put it in one actor, every read becomes a message, which very quickly can become a bottleneck in larger systems. In Erlang, theres a way around this using ETS: a shared table that lots of processes can read at once.

Another issue is that actors can only handle messages as fast as they can process them. If other actors are sending messages faster than one can handle then its mailbox just continues to grow. There are ways to limit how much work is being sent to an actor with backpressure.

## This Site is Made of Actors
This site run on Elixir, so its a bunch of actors too, and you can watch them. At the bottom of the [internals page](/internals) theres a live map of every process the site is running.

Each circle is one actor, solid lines are links and dashed lines are monitors (the same connections supervisors user to notice when something crashes). The dots moving along the lines show which actors are busy with messages. When you open the page you show up as your own actor, and so does everyone else actively on the site.

If you click any of the circles, you can look into it and see how much memory it uses, how much work its doing, and how many messages are waiting in its mailbox.
