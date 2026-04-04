import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { TopNavbar } from "./Components/Layouts/top-navbar/top-navbar";
import { Sidebar } from "./Components/Layouts/sidebar/sidebar";

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, TopNavbar, Sidebar],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  protected readonly title = signal('admin');
}
