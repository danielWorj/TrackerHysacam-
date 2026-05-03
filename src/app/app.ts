import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { Sidebar } from "./Components/Layouts/sidebar/sidebar";
import { TopNavbar } from "./Components/Layouts/top-navbar/top-navbar";

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, Sidebar, TopNavbar],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  protected readonly title = signal('admin');
}
