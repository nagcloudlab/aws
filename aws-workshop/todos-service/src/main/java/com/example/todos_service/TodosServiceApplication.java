package com.example.todos_service;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.RestController;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "todos")
class Todo {

	@Id
	private String id;
	private String title;
	private boolean completed;

	public Todo() {
	}

	public Todo(String id, String title, boolean completed) {
		this.id = id;
		this.title = title;
		this.completed = completed;
	}

	public String getId() {
		return id;
	}

	public void setId(String id) {
		this.id = id;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public boolean isCompleted() {
		return completed;
	}

	public void setCompleted(boolean completed) {
		this.completed = completed;
	}

}

interface TodoRepository extends org.springframework.data.jpa.repository.JpaRepository<Todo, String> {
}

@RestController
class TodoController {

	private final TodoRepository repository;

	public TodoController(TodoRepository repository) {
		this.repository = repository;
	}

	@org.springframework.web.bind.annotation.GetMapping("/todos")
	public java.util.List<Todo> getAllTodos() {
		return repository.findAll();
	}

	@org.springframework.web.bind.annotation.PostMapping("/todos")
	public Todo createTodo(@org.springframework.web.bind.annotation.RequestBody Todo todo) {
		return repository.save(todo);
	}

	@org.springframework.web.bind.annotation.PutMapping("/todos/{id}")
	public java.util.Optional<Todo> updateTodo(@org.springframework.web.bind.annotation.PathVariable String id,
			@org.springframework.web.bind.annotation.RequestBody Todo updatedTodo) {
		return repository.findById(id).map(todo -> {
			todo.setTitle(updatedTodo.getTitle());
			todo.setCompleted(updatedTodo.isCompleted());
			return repository.save(todo);
		});
	}

	@org.springframework.web.bind.annotation.DeleteMapping("/todos/{id}")
	public void deleteTodo(@org.springframework.web.bind.annotation.PathVariable String id) {
		repository.deleteById(id);
	}
}

@SpringBootApplication
public class TodosServiceApplication {

	public static void main(String[] args) {
		SpringApplication.run(TodosServiceApplication.class, args);
	}

}
